//
//  CameraCapturing.swift
//  BelloHub
//

import UIKit

/// The camera behind the Camera screen (5.8). The technology sits behind this protocol so the screen is tested with a
/// fake and the owner can refine the real capture later (D53). A shot comes back as bytes in memory: it is never
/// written to the camera roll (docs/05-DATA-MODEL.md, "Photos pipeline"), and the bytes go to `PhotoProcessing`.
@MainActor
protocol CameraCapturing: AnyObject {
    /// Whether this device has a camera it can use. A simulator does not: the screen then offers the photo library.
    var hasCamera: Bool { get }
    var supportsFlash: Bool { get }
    /// Starts the live preview. Call only once the camera permission is granted.
    func start() async
    func stop()
    /// The zooms this iPhone offers without losing sharpness; `.wide` always. Ask after `start()`.
    func zooms() async -> [CameraZoom]
    func setZoom(_ zoom: CameraZoom) async
    func setFlash(_ isOn: Bool)
    /// Holds exposure, white balance and zoom at `settings` (the After matches its Before, D143f).
    func lock(to settings: CaptureSettings) async
    /// Back to automatic exposure and white balance. The zoom stays.
    func unlock() async
    /// Takes one photo and returns its bytes, in memory only, with the settings it was taken with.
    func capture() async throws -> CapturedShot
    /// Level, movement and light while somebody listens; measuring stops when the listener does.
    func readings() -> AsyncStream<CameraReading>
    /// The view that shows the live preview, for `CameraPreview`.
    func makePreviewView() -> UIView
}
