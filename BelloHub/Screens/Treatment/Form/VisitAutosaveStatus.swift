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
        Group {
            switch state {
            case .idle:
                line(icon: Image(icon: .lock), text: Text("visitForm.autosave.idle"))
            case .saving:
                HStack(spacing: Spacing.xs) {
                    ProgressView().controlSize(.mini).accessibilityHidden(true)
                    Text("visitForm.autosave.saving").fixedSize(horizontal: false, vertical: true)
                }
            case .saved(let date):
                line(icon: Image(icon: .check), text: Text(spoken: savedText(date), locale: locale))
            case .failed:
                // Retry beside the line only while both fit whole; under it otherwise (ROW-1).
                LabelValueLayout(spacing: Spacing.sm) {
                    line(icon: Image(icon: .alert), text: Text("visitForm.autosave.failed"))
                    Button(action: onRetry) { Text("treatmentFlow.retry") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("visitForm.autosave.retry")
                }
            }
        }
        .font(Typography.footnote)
        .foregroundStyle(state == .failed ? Palette.coralText : Palette.ink2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitForm.autosave")
    }

    private func line(icon: Image, text: Text) -> some View {
        HStack(spacing: Spacing.xs) {
            icon.accessibilityHidden(true)
            text.fixedSize(horizontal: false, vertical: true)
        }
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
