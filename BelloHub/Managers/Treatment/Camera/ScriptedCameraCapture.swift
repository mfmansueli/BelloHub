//
//  ScriptedCameraCapture.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiCamera scripted`: a camera that "takes" a generated picture, because a simulator has none, and measures what
/// `-uiCameraState` says (`ScriptedCameraState`). DEBUG only; it never ships.
@MainActor
final class ScriptedCameraCapture: CameraCapturing {
    let hasCamera = true
    let supportsFlash = true
    private let state: ScriptedCameraState
    private var flashOn = false
    private var zoom = CameraZoom.wide
    private var locked: CaptureSettings?

    init(state: ScriptedCameraState = []) {
        self.state = state
    }

    func start() async {}

    func stop() {}

    func zooms() async -> [CameraZoom] { state.contains(.zoom) ? CameraZoom.allCases : [.wide] }

    func setZoom(_ zoom: CameraZoom) async { self.zoom = zoom }

    func setFlash(_ isOn: Bool) { flashOn = isOn }

    func lock(to settings: CaptureSettings) async { locked = settings }

    func unlock() async { locked = nil }

    func capture() async throws -> CapturedShot {
        let size = CGSize(width: 1200, height: 1600)
        let data = UIGraphicsImageRenderer(size: size).jpegData(withCompressionQuality: 0.9) { context in
            ScriptedCameraScene.draw(in: context.cgContext, size: size)
        }
        let automatic = CaptureSettings(
            exposureSeconds: 1.0 / 60, iso: 100, redGain: 2, greenGain: 1, blueGain: 2, zoomFactor: zoom.rawValue,
            usedFlash: flashOn
        )
        return CapturedShot(data: data, settings: locked ?? automatic)
    }

    /// A measure five times a second while the screen listens.
    func readings() -> AsyncStream<CameraReading> {
        AsyncStream { continuation in
            let task = Task { [weak self] in
                while !Task.isCancelled, let self {
                    continuation.yield(self.reading)
                    try? await Task.sleep(for: .milliseconds(200))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func makePreviewView() -> UIView {
        ScriptedPreviewView()
    }

    private var reading: CameraReading {
        CameraReading(
            roll: state.contains(.tilted) ? 7 : 0,
            rotationRate: state.contains(.shaky) ? 2 : 0,
            brightness: state.contains(.lowLight) && !flashOn ? 1 : 8
        )
    }
}

/// Draws the scene at whatever size the preview has.
private final class ScriptedPreviewView: UIView {
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        ScriptedCameraScene.draw(in: context, size: bounds.size)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        setNeedsDisplay()
    }
}
#endif
