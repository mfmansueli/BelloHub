//
//  ToastService+ClientForm.swift
//  BelloHub
//

import Foundation

extension ToastService {
    /// Shows one of the client form's toasts (`ClientFormFeedback`), with its pill and haptic.
    func show(_ feedback: ClientFormFeedback, action: ToastAction? = nil) {
        show(feedback.text, kind: feedback.feedback.toastKind, feedback: feedback.feedback, action: action)
    }

    func showOnReturn(_ feedback: ClientFormFeedback, action: ToastAction? = nil) {
        showOnReturn(feedback.text, kind: feedback.feedback.toastKind, feedback: feedback.feedback, action: action)
    }
}
