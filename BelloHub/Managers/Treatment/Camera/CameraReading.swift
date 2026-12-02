//
//  CameraReading.swift
//  BelloHub
//

/// What the iPhone measures while the camera is open, a few times a second. Nil where it cannot tell.
struct CameraReading: Equatable, Sendable {
    /// How far the iPhone leans sideways, in degrees: positive clockwise, 0 when straight. Nil when it points at the
    /// floor or the ceiling, where "straight" means nothing.
    var roll: Double?
    /// How fast it moves, in radians a second.
    var rotationRate: Double?
    /// How bright the scene is (exposure value at ISO 100).
    var brightness: Double?
}
