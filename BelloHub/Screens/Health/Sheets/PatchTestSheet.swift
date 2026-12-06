//
//  PatchTestSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet that records a patch test: the product, where it was tried, when, how long the skin was watched and what
/// happened. Product and place are one tap each: her products and her profession's places (D188 H2.6). The result
/// comes 24 to 72 hours later, so she can save with "See later": the test waits in Documents → Waiting and the app
/// reminds her when the watch time ends, with a generic text. A saved test opens in the same sheet to be changed
/// (CLI-05). Sealed in the vault when she saves.
struct PatchTestSheet: View {
    @Bindable var viewModel: PatchTestViewModel
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    BelloTextField(
                        title: "patch.product", text: $viewModel.draft.product, prompt: "patch.product.prompt",
                        isSensitive: true, identifier: "patch.productField"
                    )
                    chips(viewModel.productSuggestions, selection: $viewModel.draft.product, id: "patch.product")
                }
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    BelloTextField(
                        title: "patch.area", text: $viewModel.draft.area, prompt: "patch.area.prompt",
                        isSensitive: true, identifier: "patch.areaField"
                    )
                    chips(places, selection: $viewModel.draft.area, id: "patch.place")
                }
                DateFieldRow(
                    title: Text("patch.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2),
                    selection: $viewModel.draft.testedAt, identifier: "patch.datePicker"
                )
                .tint(Palette.roseText)
                hoursPicker
                resultPicker
                BelloNoteField(
                    title: Text("patch.notes"), text: $viewModel.draft.notes, prompt: "healthForm.optional",
                    isSensitive: true, identifier: "patch.notesField"
                )
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg)
        }
        .pinnedHeader {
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
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { saveBar }
        .onClientMist(viewModel.clientID)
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

    /// Three fixed watch times: a segmented control (D108 rule 3).
    private var hoursPicker: some View {
        SegmentedChoiceRow(
            title: "patch.hours", selection: $viewModel.draft.observedHours, options: PatchTest.observationOptions,
            label: { duration($0) }, identifier: "patch.hoursPicker"
        )
    }

    /// "Check later" and three results, none chosen for her (CLI-05): a segmented control with no segment on until she
    /// picks one. "Check later" says when the test is ready: that time, not the reminder's, which quiet hours can move
    /// and which needs notifications on.
    private var resultPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SegmentedChoiceRow(
                title: "patch.result", selection: $viewModel.draft.choice,
                options: Self.choices, label: { choiceTitle($0) },
                identifier: "patch.resultPicker"
            )
            if let remindAt = viewModel.reminderAt {
                Label {
                    Text(spoken: LocalizedStringResource(
                        "patch.reminder", defaultValue: "Ready to check on \(formatters.dateTime(remindAt))"
                    ), locale: locale)
                } icon: {
                    Image(icon: .bell)
                }
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("patch.reminder")
            } else if viewModel.draft.choice == nil {
                Text("patch.result.choose")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("patch.result.choose")
            }
        }
    }

    /// In the order the sheet offers them, as optionals: the draft starts with none.
    private static let choices: [PatchTestChoice?] = PatchTestChoice.allCases.map(\.self)

    /// The choice as the control shows it; "Choose" while none is picked (only the menu row at large text shows it).
    private func choiceTitle(_ choice: PatchTestChoice?) -> String {
        (choice?.title ?? LocalizedStringResource("choice.choose", defaultValue: "Choose")).resolved(in: locale)
    }

    private var places: [String] {
        viewModel.placeSuggestions.map { $0.title.resolved(in: locale) }
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: "USD")
    }

    /// One tap fills the field; the field stays free for anything else ("+ Other" is the field itself).
    @ViewBuilder
    private func chips(_ values: [String], selection: Binding<String>, id: String) -> some View {
        if !values.isEmpty {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                    Button { selection.wrappedValue = value } label: { Text(verbatim: value) }
                        .buttonStyle(.belloChip(selected: selection.wrappedValue == value))
                        .accessibilityAddTraits(selection.wrappedValue == value ? .isSelected : [])
                        .accessibilityIdentifier("\(id).\(index)")
                }
            }
        }
    }

    /// "24 hr": the hours the skin was watched, in the reader's language.
    private func duration(_ hours: Int) -> String {
        formatters.duration(minutes: hours * 60)
    }

    private var saveBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                // Level 3 (D125): a save that failed sits on a card next to the button that failed.
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message)
                        .accessibilityAddTraits(.updatesFrequently)
                        .accessibilityIdentifier("patch.error")
                }
                Button { viewModel.save() } label: { Text("health.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    // `canSave` is false while saving too: the spinner says it works, not a greyed-out button.
                    .disabled(!viewModel.canSave && !viewModel.isSaving)
                    .accessibilityIdentifier("patch.saveButton")
            }
        }
    }
}
