//
//  TreatmentFailureNotice.swift
//  BelloHub
//

import SwiftUI

/// What went wrong in the flow, in her language and without technical words, with the way forward. By notice level
/// (D125, docs/plans/notice-levels.md): a failed save risks her words, so it is the level 3 card with "Try again";
/// the others lose nothing (a picture, a draft still saved, words kept as notes) and are a level 1 line.
struct TreatmentFailureNotice: View {
    let failure: TreatmentFlowViewModel.Failure
    var onRetry: (() -> Void)?
    /// For a failure a retry cannot fix (a picture that could not be used): she reads it and puts it away.
    var onDismiss: (() -> Void)?

    @Environment(\.locale) private var locale

    var body: some View {
        // A save and a failed organizing are level-3 notices with Try again inside (CV-DT5).
        if failure == .save || failure == .organize {
            ErrorNotice(message: message, actionTitle: actionTitle, action: onRetry ?? onDismiss)
                .accessibilityIdentifier("treatmentFlow.failure")
        } else {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
                if let action = onRetry ?? onDismiss, let actionTitle {
                    Button(action: action) { Text(actionTitle) }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("treatmentFlow.failure.action")
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("treatmentFlow.failure")
        }
    }

    private var actionTitle: LocalizedStringKey? {
        if onRetry != nil { return "treatmentFlow.retry" }
        return onDismiss == nil ? nil : "recordHistory.error.dismiss"
    }

    private var message: String {
        switch failure {
        case .save:
            LocalizedStringResource(
                "treatmentFlow.error.save", defaultValue: "We could not save this record. Nothing was lost: try again."
            ).resolved(in: locale)
        case .photo:
            LocalizedStringResource(
                "treatmentFlow.error.photo", defaultValue: "Couldn't use that photo. Take it again or choose another."
            ).resolved(in: locale)
        case .delete:
            LocalizedStringResource(
                "treatmentFlow.error.delete", defaultValue: "The draft could not be deleted. It is still saved."
            ).resolved(in: locale)
        case .organize:
            LocalizedStringResource(
                "treatmentFlow.organize.failed", defaultValue: "Couldn't organize it right now. Your words are saved."
            ).resolved(in: locale)
        case .reuse(let name):
            LocalizedStringResource(
                "treatmentFlow.error.reuse",
                defaultValue: "We could not save “\(name)” for next time. It is still in this visit."
            ).resolved(in: locale)
        }
    }
}
