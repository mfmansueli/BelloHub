//
//  CaptureSettings.swift
//  BelloHub
//

/// The light and zoom a photo was taken with, so the After can be taken with the same ones as its Before (D143f): the
/// difference in the pair is then the treatment, not the lamp. Plain numbers, nothing about the client. It is kept in
/// memory and, sealed, with the photo in the vault (`Photo.captureSettings`); never anywhere else.
struct CaptureSettings: Hashable, Codable, Sendable {
    /// How long the sensor was open, in seconds.
    var exposureSeconds: Double
    var iso: Float
    /// White-balance gains, which decide how warm or cold the picture is.
    var redGain: Float
    var greenGain: Float
    var blueGain: Float
    var zoomFactor: Double
    /// Whether the flash was on.
    var usedFlash: Bool
}
