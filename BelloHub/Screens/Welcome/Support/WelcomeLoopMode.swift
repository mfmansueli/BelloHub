//
//  WelcomeLoopMode.swift
//  BelloHub
//

import Foundation

/// How the welcome loop shows itself (D194, docs/09-MOTION.md): moving, or as six stills that change with a short
/// crossfade when nothing may move (Reduce Motion) or the battery is saved (Low Power Mode). And whether its clock
/// runs: not while she paused it, the screen is away, the app is not active, or a picture or a UI test holds it.
/// Pure, so the matrix is tested without a view.
enum WelcomeLoopMode: Equatable, Sendable {
    case moving
    case stills

    static func mode(reduceMotion: Bool, lowPowerMode: Bool) -> WelcomeLoopMode {
        reduceMotion || lowPowerMode ? .stills : .moving
    }

    /// Whether the clock runs.
    static func plays(isPausedByUser: Bool, isVisible: Bool, isActive: Bool, isHeld: Bool) -> Bool {
        !isPausedByUser && isVisible && isActive && !isHeld
    }
}
