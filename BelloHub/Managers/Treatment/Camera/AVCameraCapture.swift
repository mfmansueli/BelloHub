//
//  AVCameraCapture.swift
//  BelloHub
//

import AVFoundation
import UIKit

/// The real camera: a back-camera `AVCaptureSession` with a photo output. It only ever returns bytes; nothing here
/// touches `PHPhotoLibrary`, so a shot cannot reach the camera roll.
@MainActor
final class AVCameraCapture: CameraCapturing {
    private let handle = CameraSessionHandle()
    private let motion = PhoneMotionHandle()
    private var flashOn = false

    var hasCamera: Bool { handle.hasCamera }
    var supportsFlash: Bool { handle.supportsFlash }

    func start() async { await handle.start() }

    func stop() { handle.stop() }

    func zooms() async -> [CameraZoom] { await handle.zooms() }

    func setZoom(_ zoom: CameraZoom) async { await handle.setZoom(factor: zoom.rawValue) }

    func setFlash(_ isOn: Bool) { flashOn = isOn }

    func lock(to settings: CaptureSettings) async { await handle.lock(to: settings) }

    func unlock() async { await handle.unlock() }

    func capture() async throws -> CapturedShot { try await handle.capture(flashOn: flashOn) }

    func readings() -> AsyncStream<CameraReading> {
        let handle = handle
        return motion.readings { handle.brightness }
    }

    func makePreviewView() -> UIView {
        let view = CameraPreviewUIView()
        view.previewLayer.videoGravity = .resizeAspectFill
        handle.attach(to: view.previewLayer)
        return view
    }
}
