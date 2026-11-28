//
//  PatchTestSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet that records a patch test: the product, where it was tried, when, how long the skin was watched and what
/// happened. A saved test opens in the same sheet to be changed (CLI-05). Sealed in the vault when she saves.
struct PatchTestSheet: View {
    @Bindable var viewModel: PatchTestViewModel
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHeader(
                    title: viewModel.isEditing ? "patch.edit.title" : "health.patch.record", subtitle: "health.private",
                    closeLabel: "common.close",
                    closeIdentifier: "patch.closeButton",
                    // Close used to drop what she typed without asking (toasts.md 4.3, C40).
                    closeQuestion: DiscardChangesDialog(
                        isPresented: $asksDiscard, identifier: "patch.discardButton", onDiscard: { dismiss() }
                    ),
                    onClose: close
                )
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    BelloTextField(
                        title: "patch.product", text: $viewModel.draft.product, prompt: "patch.product.prompt",
                        isSensitive: true, identifier: "patch.productField"
                    )
                    BelloTextField(
                        title: "patch.area", text: $viewModel.draft.area, prompt: "patch.area.prompt",
                        isSensitive: true, identifier: "patch.areaField"
                    )
                    DatePicker(selection: $viewModel.draft.testedAt, displayedComponents: .date) {
                        Text("patch.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    }
                    .tint(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier("patch.datePicker")
                    hoursPicker
                    resultPicker
                    BelloNoteField(
                        title: Text("patch.notes"), text: $viewModel.draft.notes, prompt: "healthForm.optional",
                        isSensitive: true, identifier: "patch.notesField"
                    )
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.lg)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { saveBar }
        .background(Palette.bg)
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(viewModel.hasChanges)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
    }

    private func close() {
        if viewModel.hasChanges { asksDiscard = true } else { dismiss() }
    }

    // MARK: - Parts

    /// A key, not a String: a ternary of literals would be a String and show the key itself.
    private var saveTitle: LocalizedStringKey { viewModel.isEditing ? "patch.saveChanges" : "patch.save" }

    /// Three fixed watch times: a segmented control (D108 rule 3).
    private var hoursPicker: some View {
        SegmentedChoiceRow(
            title: "patch.hours", selection: $viewModel.draft.observedHours, options: PatchTest.observationOptions,
            label: { duration($0) }, identifier: "patch.hoursPicker"
        )
    }

    /// Three results, none chosen for her (CLI-05): a segmented control with no segment on until she picks one.
    private var resultPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SegmentedChoiceRow(
                title: "patch.result", selection: $viewModel.draft.result,
                options: Self.results, label: { resultTitle($0) },
                identifier: "patch.resultPicker"
            )
            if viewModel.draft.result == nil {
                Text("patch.result.choose")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("patch.result.choose")
            }
        }
    }

    /// In the order the sheet offers them, as optionals: the draft starts with none.
    private static let results: [PatchTestResult?] = [.noReaction, .mildReaction, .reaction]

    /// The result as the control shows it; "Choose" while none is picked (only the menu row at large text shows it).
    private func resultTitle(_ result: PatchTestResult?) -> String {
        let key: LocalizedStringResource = switch result {
        case .noReaction: "health.patch.result.none"
        case .mildReaction: "health.patch.result.mild"
        case .reaction: "health.patch.result.reaction"
        case nil: LocalizedStringResource("choice.choose", defaultValue: "Choose")
        }
        return key.resolved(in: locale)
    }

    /// "24 hr": the hours the skin was watched, in the reader's language.
    private func duration(_ hours: Int) -> String {
        Formatters(locale: locale, timeZone: .current, currencyCode: "USD").duration(minutes: hours * 60)
    }

    private var saveBar: some View {
        VStack(spacing: Spacing.sm) {
            if let message = viewModel.errorMessage {
                Text(verbatim: message)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("patch.error")
            }
            Button { viewModel.save() } label: { Text(saveTitle) }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isSaving)
            // `canSave` is false while saving too: the spinner says it works, not a greyed-out button.
            .disabled(!viewModel.canSave && !viewModel.isSaving)
            .accessibilityIdentifier("patch.saveButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}
