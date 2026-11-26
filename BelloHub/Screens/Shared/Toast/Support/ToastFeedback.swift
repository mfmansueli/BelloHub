//
//  ToastFeedback.swift
//  BelloHub
//

import SwiftUI

/// The toast's pure mappings for the host: a kind to its round icon, a result to the haptic SwiftUI plays. The
/// result table itself (`FeedbackKind`) lives in Models, so view models name results without SwiftUI.
enum ToastFeedback {
    static func glyph(for kind: ToastKind) -> ToastPill.Glyph {
        switch kind {
        case .done: .done
        case .sent: .sent
        case .waiting: .waiting
        case .problem: .problem
        case .working: .working
        }
    }

    static func sensory(_ haptic: FeedbackHaptic) -> SensoryFeedback {
        switch haptic {
        case .success: .success
        case .warning: .warning
        case .error: .error
        }
    }

    /// The haptic a toast plays when its icon lands: its result's, and none while it is working (the result that
    /// ends the work plays its own).
    static func haptic(for toast: Toast) -> SensoryFeedback? {
        toast.feedback.map { sensory($0.haptic) }
    }
}
