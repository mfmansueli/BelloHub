//
//  ConfirmationCue.swift
//  BelloHub
//

import Foundation

/// How long the inline confirmation check takes to draw (docs/09-MOTION.md section 3.6). Pure, so it is tested without
/// a view. The brief seal over a screen (`confirmationSeal`) is gone: its moments are toasts now (docs/plans/toasts.md
/// section 1.16), and the result steps keep `SuccessSeal`, which reads the motion policy itself.
enum ConfirmationCue {
    /// How long the check of the inline variant takes to draw: `Motion.Duration.draw`, and nothing with Reduce Motion.
    static func inlineDrawDuration(policy: MotionPolicy) -> Double {
        policy.allowsMovement ? Motion.Duration.draw : 0
    }
}
