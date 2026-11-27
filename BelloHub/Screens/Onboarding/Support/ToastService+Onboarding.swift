//
//  ToastService+Onboarding.swift
//  BelloHub
//

import Foundation

extension ToastService {
    /// Shows one of the setup's toasts (`OnboardingFeedback`), with its pill and haptic.
    func show(_ feedback: OnboardingFeedback, action: ToastAction? = nil) {
        show(feedback.text, kind: feedback.feedback.toastKind, feedback: feedback.feedback, action: action)
    }
}
