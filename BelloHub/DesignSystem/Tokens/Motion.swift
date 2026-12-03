//
//  Motion.swift
//  BelloHub
//

import SwiftUI

/// The single motion language (decision D20, docs/09-MOTION.md). Nothing in `Screens/` invents an
/// animation: it uses the helpers in `DesignSystem/Motion/`, which use these tokens.
enum Motion {
    /// Ease-out quint, `cubic-bezier(0.22, 1, 0.36, 1)`: fast start, long soft landing.
    static func ease(_ duration: Double = Duration.rise) -> Animation {
        .timingCurve(0.22, 1.0, 0.36, 1.0, duration: duration)
    }

    /// One soft overshoot, `cubic-bezier(0.30, 1.25, 0.50, 1)`, only for the success circle.
    static func soft(_ duration: Double = Duration.pop) -> Animation {
        .timingCurve(0.30, 1.25, 0.50, 1.0, duration: duration)
    }

    enum Duration {
        static let press = 0.24
        static let fade = 0.28
        static let rise = 0.56
        static let sheet = 0.46
        static let pop = 0.62
        static let ring = 1.1
        static let draw = 0.5
        static let sheen = 1.5
        static let glow = 14.0
        static let pulse = 2.6
        static let bar = 0.5
        /// A value or a row that changes in place (docs/09-MOTION.md section 3.10, added 2026-10-12).
        static let change = 0.3
        /// The longest a change takes with Reduce Motion: a crossfade, never a movement.
        static let reducedFade = 0.2
        /// The white flash when a photo is taken.
        static let flash = 0.12
        /// One beat of the unread dot's ring. Two of them fit the 5 s that WCAG 2.2.2 allows moving information
        /// before it must stop (`UnreadPulse`).
        static let dotPulse = 2.5
        /// A count ring drawing in from empty to its value while its number counts up (`CountRing`, Plan's hero).
        static let gauge = 0.9
        /// One crossing of the shine band over a primary button (`ShineSweep`).
        static let shineSweep = 0.8
    }

    /// How far a block travels while it fades in.
    static let riseOffset: CGFloat = 14
    /// Seconds between siblings, for the first nine.
    static let stagger = 0.04
    /// Number of siblings that get a stagger; every one after them shares the last delay.
    static let staggeredCount = 9
    static let lateDelay = 0.36
    /// The bottom action bar rises last.
    static let barDelay = 0.18
    static let pressScale: CGFloat = 0.97
    static let pressScaleRow: CGFloat = 0.985
    /// How much a pressed row or chip dims, and how much when nothing may shrink (Reduce Motion).
    static let pressOpacity = 0.97
    static let pressOpacityStill = 0.6
    /// A row or a card that cannot be used now.
    static let disabledOpacity = 0.5
    /// Peak opacity of the white capture flash.
    static let flashOpacity = 0.2
    /// How many times the unread dot pulses after it appears, then it rests (decided 2026-11-26: at most twice, 5 s).
    static let dotPulseCount = 2
    /// The longest any information may move by itself before it stops (WCAG 2.2.2 Pause, Stop, Hide).
    static let ambientInformationBudget = 5.0
    /// A count ring starts drawing this long after it appears, once the screen has arrived.
    static let gaugeDelay = 0.2
    /// Seconds from the start of one shine crossing to the next, and before the first (the button arrives first).
    static let shineInterval = 3.6
    static let shineFirstDelay = 1.2
    /// Peak opacity of the shine band; the label under its brightest point is measured (`ShineContrastTests`).
    static let shinePeakOpacity = 0.35
    /// Decoration that repeats by itself (the hero's drift, the shine) stops after this long on screen.
    static let ambientLimit: TimeInterval = 60
    /// The speed of the drifting mist, its only number (`MistDrift`, D164): the seconds of its fastest cloud's round.
    /// The others take 1.2, 1.3 and 1.4 times as long. Smaller is faster.
    static let mistRound: TimeInterval = 40
    /// Between two frames of the hero's drift: the mist covers about 33 pt a second, and at 20 frames its steps showed.
    static let ambientFrame: TimeInterval = 1.0 / 30
    /// The hero's sheen waits for the screen to arrive, and how bright its middle is.
    static let sheenDelay = 0.55
    static let sheenPeakOpacity = 0.11
    /// How long a screen's first blocks take to be in place; a block that comes later is not part of the arrival.
    static let arrivalWindow = lateDelay + Duration.rise

    /// Delay for the block at `index` of a screen's top-level blocks.
    static func arrivalDelay(index: Int) -> Double {
        index < staggeredCount ? Double(max(index, 0)) * stagger : lateDelay
    }
}
