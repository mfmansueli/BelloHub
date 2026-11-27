//
//  UnreadPulse.swift
//  BelloHub
//

import Foundation

/// The unread dot's pulse budget (docs/09-MOTION.md section 3.8). The dot carries information ("something new"),
/// so its movement must stop within 5 s (WCAG 2.2.2): it pulses at most `Motion.dotPulseCount` times and then rests,
/// still visible. Off with Reduce Motion, Low Power Mode and in UI tests, like every loop. Pure, so the budget is
/// tested without a view.
enum UnreadPulse {
    /// How many beats the dot plays after it appears.
    static func pulses(policy: MotionPolicy) -> Int {
        policy.allowsAmbient ? Motion.dotPulseCount : 0
    }

    /// How long the dot moves in total.
    static func totalDuration(policy: MotionPolicy) -> Double {
        Double(pulses(policy: policy)) * Motion.Duration.dotPulse
    }

    /// Whether the ring is still beating `elapsed` seconds after the dot appeared.
    static func isPulsing(elapsed: TimeInterval, policy: MotionPolicy) -> Bool {
        elapsed >= 0 && elapsed < totalDuration(policy: policy)
    }
}
