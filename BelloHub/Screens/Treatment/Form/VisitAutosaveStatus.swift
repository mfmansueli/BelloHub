//
//  VisitAutosaveStatus.swift
//  BelloHub
//

import SwiftUI

/// The small line that says where the draft stands: saving, saved at a time, or not saved with a retry. It never
/// asks for attention while things work; a failure is said plainly, with what she wrote still on screen.
struct VisitAutosaveStatus: View {
    let state: AutosaveState
    let isFinalized: Bool
    /// On the iPhone's clock (`TreatmentFlowViewModel.phoneClock`): the time must match the status bar.
    let formatters: Formatters
    let onRetry: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        // Notice level 1 (D126): a status line, no box; only a failure takes the alert color and a retry.
        Group {
            switch state {
            case .idle:
                StatusLine(text: Text("visitForm.autosave.idle"), icon: .lock)
            case .saving:
                StatusLine(text: Text("visitForm.autosave.saving"), isBusy: true)
            case .saved(let date):
                StatusLine(text: Text(spoken: savedText(date), locale: locale), icon: .check)
            case .failed:
                // Retry beside the line only while both fit whole; under it otherwise (ROW-1).
                LabelValueLayout(spacing: Spacing.sm) {
                    StatusLine(text: Text("visitForm.autosave.failed"), icon: .alert, tone: .attention)
                    Button(action: onRetry) { Text("treatmentFlow.retry") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("visitForm.autosave.retry")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitForm.autosave")
    }

    private func savedText(_ date: Date) -> String {
        let time = formatters.time(date)
        return isFinalized
            ? LocalizedStringResource("visitForm.autosave.savedRecord", defaultValue: "Record saved at \(time)")
                .resolved(in: locale)
            : LocalizedStringResource("visitForm.autosave.savedDraft", defaultValue: "Draft saved at \(time)")
                .resolved(in: locale)
    }
}
