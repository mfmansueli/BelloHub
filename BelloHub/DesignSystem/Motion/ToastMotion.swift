//
//  ToastMotion.swift
//  BelloHub
//

import SwiftUI

/// How a toast arrives, leaves and how its icon moves once (docs/plans/toasts.md section 1.4). Pure and driven by
/// `MotionPolicy`, so the timings are tested like `MotionChange`. Everything is over by about 0.65 s; nothing loops,
/// so Low Power Mode changes nothing.
enum ToastMotion {
    /// How the pill comes in and goes.
    enum Entrance: Equatable {
        /// `-uiTesting`: it appears and goes at once.
        case none
        /// Reduce Motion or Prefer Cross-Fade: a short fade only.
        case fade(duration: Double)
        /// A fade and a short drop from above.
        case drop(offset: CGFloat, duration: Double)
    }

    /// How the round icon arrives.
    enum GlyphArrival: Equatable {
        /// Still and finished (Reduce Motion, UI tests).
        case settled
        /// The kind's one gesture.
        case animated
    }

    static let dropOffset: CGFloat = 8
    static let entranceDuration = 0.28
    /// Shorter than the entrance, so a new toast taking the place never crosses the old one in flight.
    static let exitDuration = 0.2

    // MARK: Icon timings (seconds from arrival)

    static let discDelay = 0.05
    static let discDuration = 0.32
    static let discStartScale: CGFloat = 0.5
    static let checkDelay = 0.2
    static let checkDuration = 0.3
    static let planeDelay = 0.15
    static let planeDuration = 0.3
    /// How far the plane slides in the reading direction (leftwards in Arabic, through `Directional`).
    static let planeTravel: CGFloat = 6
    static let clockDelay = 0.2
    static let shakeDelay = 0.2
    /// The "!" shakes pinned at its foot: these angles, evenly over `shakeDuration`.
    static let shakeAngles: [Double] = [-12, 9, -4, 0]
    static let shakeDuration = 0.4
    /// When the haptic plays: as the glyph lands.
    static let glyphLands = 0.2

    static func entrance(policy: MotionPolicy) -> Entrance {
        guard policy.allowsFade else { return .none }
        // The drop travels, so Prefer Cross-Fade fades it too; the glyph's small gesture stays (like a press).
        guard policy.allowsTravel else { return .fade(duration: Motion.Duration.reducedFade) }
        return .drop(offset: dropOffset, duration: entranceDuration)
    }

    static func exit(policy: MotionPolicy) -> Double {
        policy.allowsFade ? exitDuration : 0
    }

    static func glyphArrival(policy: MotionPolicy) -> GlyphArrival {
        policy.allowsMovement ? .animated : .settled
    }

    /// The haptic waits for the glyph to land; with nothing moving it plays at once.
    static func hapticDelay(policy: MotionPolicy) -> Double {
        policy.allowsMovement ? glyphLands : 0
    }

    /// When the last movement ends, for the "over by about 0.65 s" budget.
    static var settlesBy: Double {
        [discDelay + discDuration, checkDelay + checkDuration, planeDelay + planeDuration, shakeDelay + shakeDuration]
            .max() ?? 0
    }

    /// The transition the pill uses for an entrance.
    static func transition(for entrance: Entrance) -> AnyTransition {
        switch entrance {
        case .none: .identity
        case .fade: .opacity
        case .drop(let offset, _): .opacity.combined(with: .offset(y: -offset))
        }
    }

    /// The animation of a change of toast (in or out).
    static func animation(for entrance: Entrance, leaving: Bool) -> Animation? {
        switch entrance {
        case .none: nil
        case .fade(let duration):
            .easeOut(duration: leaving ? exitDuration : duration)
        case .drop(_, let duration):
            if leaving { .easeOut(duration: exitDuration) } else { Motion.ease(duration) }
        }
    }
}
