//
//  CameraSessionHandle.swift
//  BelloHub
//

@preconcurrency import AVFoundation
import UIKit

/// The `AVCaptureSession` and everything that must not depend on the main actor (CLAUDE.md, Concurrency): starting
/// and stopping a session blocks, so it runs on this handle's own serial queue. `@unchecked Sendable` because every
/// access to the session and the output goes through `queue`, which is the thread discipline Apple documents for
/// `AVCaptureSession`; the handle owns them and nothing else keeps a reference.
final class CameraSessionHandle: @unchecked Sendable {
    private let queue = DispatchQueue(label: "app.bellohub.camera")
    private let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var isConfigured = false
    private var delegates: [Int64: PhotoCaptureDelegate] = [:]

    var hasCamera: Bool { Self.device != nil }
    var supportsFlash: Bool { Self.device?.hasFlash ?? false }

    /// The main lens alone, not a virtual camera of several lenses: only a single lens can hold a chosen exposure
    /// (`setExposureModeCustom`), which matching the After to the Before needs.
    private static var device: AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
    }

    func start() async {
        await onQueue {
            self.configureIfNeeded()
            if self.isConfigured, !self.session.isRunning { self.session.startRunning() }
        }
    }

    func stop() {
        queue.async {
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

    func capture(flashOn: Bool) async throws -> CapturedShot {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<CapturedShot, Error>) in
            queue.async {
                guard self.isConfigured, self.session.isRunning else {
                    continuation.resume(throwing: CameraCaptureError.unavailable)
                    return
                }
                let photoSettings = AVCapturePhotoSettings()
                if self.output.supportedFlashModes.contains(flashOn ? .on : .off) {
                    photoSettings.flashMode = flashOn ? .on : .off
                }
                // Read as the shot is asked for, so they are the photo's own.
                let settings = Self.device.map { Self.settings(of: $0, flashOn: flashOn) }
                let id = photoSettings.uniqueID
                // The delegate holds the handle only until its callback arrives, where the entry is removed.
                let delegate = PhotoCaptureDelegate { result in
                    self.queue.async { self.delegates[id] = nil }
                    continuation.resume(with: result.map { CapturedShot(data: $0, settings: settings) })
                }
                self.delegates[id] = delegate
                self.output.capturePhoto(with: photoSettings, delegate: delegate)
            }
        }
    }

    /// The layer's session is set here so the preview shows what the handle runs.
    func attach(to layer: AVCaptureVideoPreviewLayer) {
        layer.session = session
    }

    // MARK: - Zoom

    /// 2x only where the sensor gives it at full sharpness (a crop of its centre, iPhone 14 Pro and later, iPhone 15
    /// and later); a plain digital zoom would soften skin.
    func zooms() async -> [CameraZoom] {
        await onQueue {
            let sharp = Self.device?.activeFormat.secondaryNativeResolutionZoomFactors ?? []
            return sharp.contains { Double($0) == CameraZoom.close.rawValue } ? CameraZoom.allCases : [.wide]
        }
    }

    func setZoom(factor: Double) async {
        await configureDevice { Self.setZoom(factor, on: $0) }
    }

    // MARK: - Light

    func lock(to settings: CaptureSettings) async {
        await configureDevice { device in
            Self.setZoom(settings.zoomFactor, on: device)
            // A time that is no number would stop the app inside AVFoundation.
            if device.isExposureModeSupported(.custom),
               settings.exposureSeconds.isFinite, settings.exposureSeconds > 0 {
                let format = device.activeFormat
                let wanted = CMTime(seconds: settings.exposureSeconds, preferredTimescale: 1_000_000)
                let duration = min(max(wanted, format.minExposureDuration), format.maxExposureDuration)
                let iso = min(max(settings.iso, format.minISO), format.maxISO)
                device.setExposureModeCustom(duration: duration, iso: iso)
            }
            if device.isLockingWhiteBalanceWithCustomDeviceGainsSupported {
                func gain(_ value: Float) -> Float { min(max(value, 1), device.maxWhiteBalanceGain) }
                device.setWhiteBalanceModeLocked(with: AVCaptureDevice.WhiteBalanceGains(
                    redGain: gain(settings.redGain), greenGain: gain(settings.greenGain),
                    blueGain: gain(settings.blueGain)
                ))
            }
        }
    }

    func unlock() async {
        await configureDevice { device in
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
            if device.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
                device.whiteBalanceMode = .continuousAutoWhiteBalance
            }
        }
    }

    /// The scene's brightness as an exposure value at ISO 100. While the exposure is held, the metered offset says how
    /// far the scene is from it, so the answer is still the scene's.
    var brightness: Double? { queue.sync { sceneBrightness } }

    private var sceneBrightness: Double? {
        guard let device = Self.device, isConfigured else { return nil }
        let seconds = device.exposureDuration.seconds
        guard seconds > 0, seconds.isFinite, device.iso > 0 else { return nil }
        let aperture = Double(device.lensAperture)
        let exposure = log2(aperture * aperture / seconds) - log2(Double(device.iso) / 100)
        return exposure + Double(device.exposureTargetOffset)
    }

    // MARK: - Private

    private static func settings(of device: AVCaptureDevice, flashOn: Bool) -> CaptureSettings {
        let gains = device.deviceWhiteBalanceGains
        return CaptureSettings(
            exposureSeconds: device.exposureDuration.seconds, iso: device.iso, redGain: gains.redGain,
            greenGain: gains.greenGain, blueGain: gains.blueGain, zoomFactor: Double(device.videoZoomFactor),
            usedFlash: flashOn
        )
    }

    private static func setZoom(_ factor: Double, on device: AVCaptureDevice) {
        device.videoZoomFactor = min(
            max(CGFloat(factor), device.minAvailableVideoZoomFactor), device.maxAvailableVideoZoomFactor
        )
    }

    private func onQueue<Value: Sendable>(_ work: @escaping @Sendable () -> Value) async -> Value {
        await withCheckedContinuation { (continuation: CheckedContinuation<Value, Never>) in
            queue.async { continuation.resume(returning: work()) }
        }
    }

    private func configureDevice(_ change: @escaping @Sendable (AVCaptureDevice) -> Void) async {
        await onQueue {
            guard let device = Self.device, (try? device.lockForConfiguration()) != nil else { return }
            change(device)
            device.unlockForConfiguration()
        }
    }

    private func configureIfNeeded() {
        guard !isConfigured, let device = Self.device,
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        session.beginConfiguration()
        session.sessionPreset = .photo
        if session.canAddInput(input), session.canAddOutput(output) {
            session.addInput(input)
            session.addOutput(output)
            isConfigured = true
        }
        session.commitConfiguration()
    }
}
