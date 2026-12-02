//
//  SteadyRules.swift
//  BelloHub
//

/// The shot waits for a steady hand (D143g), but never long: after `limit` it is taken as it is, because a photo she
/// asked for and did not get is worse than a slightly soft one.
enum SteadyRules {
    /// Moving slower than this (radians a second) counts as still.
    static let stillRate = 0.12
    static let limit = Duration.milliseconds(800)
    /// How often it looks again while it waits.
    static let step = Duration.milliseconds(50)

    /// An iPhone that cannot measure counts as still.
    static func isSteady(rotationRate: Double?) -> Bool {
        (rotationRate ?? 0) <= stillRate
    }
}
