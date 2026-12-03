//
//  VisitFormNotices.swift
//  BelloHub
//

import SwiftUI

/// What the visit form has to say above its fields: a draft that did not save, a lock, a failure, a dictation with no
/// words in it.
struct VisitFormNotices: View {
    let viewModel: TreatmentFlowViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.autosave == .failed { VisitNotSavedLine { viewModel.retryAutosave() } }
        // Level 2 (D125): the lock needs an action, not urgently; the row sends her to the visit's details, where a
        // correction is one tap (WORK-26). What the lock still allows is its VoiceOver hint.
        if viewModel.isLocked {
            ActionLine(
                text: Text("visitForm.locked.title"), actionTitle: Text("visitForm.locked.openDetails"),
                identifier: "visitForm.lockedNotice.openDetailsButton", hint: Text("visitForm.locked.message")
            ) { viewModel.path.append(.record) }
        }
        // A failed save is already the autosave line with "Try again" (level 2): its card would say it twice.
        if let failure = viewModel.failure, failure != .save || viewModel.autosave != .failed {
            // Only a failed save is retried; the autosave line retries it too.
            let retry: (() -> Void)? = failure == .save ? { viewModel.retryAutosave() } : nil
            TreatmentFailureNotice(failure: failure, onRetry: retry, onDismiss: { viewModel.failure = nil })
        }
        if viewModel.heardNothing {
            StatusLine(
                text: Text(verbatim: [
                    LocalizedStringResource("treatmentFlow.register.heardNothing.title").resolved(in: locale),
                    LocalizedStringResource("treatmentFlow.register.heardNothing.message").resolved(in: locale)
                ].joined(separator: " ")),
                icon: .mic
            )
            .accessibilityIdentifier("treatmentFlow.register.heardNothing")
        }
    }
}
