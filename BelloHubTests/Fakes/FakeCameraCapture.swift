//
//  FakeCameraCapture.swift
//  BelloHubTests
//

@testable import BelloHub
import UIKit

/// A camera that records what the screen asked of it and answers with prepared shots and measures.
@MainActor
final class FakeCameraCapture: CameraCapturing {
    var hasCamera = true
    var supportsFlash = true
    var availableZooms: [CameraZoom] = [.wide]
    var automatic = CaptureSettings(
        exposureSeconds: 0.01, iso: 80, redGain: 2, greenGain: 1, blueGain: 1.5, zoomFactor: 1, usedFlash: false
    )
    var fails = false
    private(set) var isRunning = false
    private(set) var locked: CaptureSettings?
    private(set) var zoom = CameraZoom.wide
    private(set) var flashOn = false
    private(set) var captures = 0
    private var listener: AsyncStream<CameraReading>.Continuation?

    func start() async { isRunning = true }

    func stop() { isRunning = false }

    func zooms() async -> [CameraZoom] { availableZooms }

    func setZoom(_ zoom: CameraZoom) async { self.zoom = zoom }

    func setFlash(_ isOn: Bool) { flashOn = isOn }

    func lock(to settings: CaptureSettings) async { locked = settings }

    func unlock() async { locked = nil }

    func capture() async throws -> CapturedShot {
        captures += 1
        if fails { throw CameraCaptureError.failed }
        var settings = locked ?? automatic
        settings.usedFlash = flashOn
        return CapturedShot(data: Data([UInt8(captures)]), settings: settings)
    }

    func readings() -> AsyncStream<CameraReading> {
        let (stream, continuation) = AsyncStream<CameraReading>.makeStream()
        listener = continuation
        return stream
    }

    func makePreviewView() -> UIView { UIView() }

    /// Sends one measure to the listener, if there is one.
    func measure(_ reading: CameraReading) { listener?.yield(reading) }

    func endReadings() { listener?.finish() }

    var hasListener: Bool { listener != nil }
}
