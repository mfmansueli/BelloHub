//
//  PatchTestSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet that records a patch test: the product, where it was tried, when, how long the skin was watched and what
/// happened. Product and place are one tap each: her products and her profession's places (D188 H2.6). The result
/// comes 24 to 72 hours later, so she can save with "See later": the test waits in Documents → Waiting and the app
/// reminds her when the watch time ends, with a generic text. A saved test opens in the same sheet to be changed
/// (CLI-05), from its detail's Edit (A23f). Her products and places are a checked list under their field (CV-DO6,
/// D274); Save in the corner and Cancel that asks (D271); a failed save is one notice at the top (D275). Sealed in
/// the vault when she saves.
struct PatchTestSheet: View {
    @Bindable var viewModel: PatchTestViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            form
                .navigationTitle(Text(viewModel.isEditing ? "patch.edit.title" : "health.patch.record"))
                .navigationBarTitleDisplayMode(.inline)
                .navigationSubtitle(Text("health.private"))
                .editorToolbar(
                    hasChanges: viewModel.hasChanges, canSave: viewModel.canSave, idPrefix: "patch",
                    onSave: viewModel.save
                )
                .failureNotice(viewModel.errorMessage, identifier: "patch.error")
                .onClientMist(viewModel.clientID)
        }
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
    }

    private var form: some View {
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
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Parts

    /// Three fixed watch times: a segmented control (D108 rule 3).
    private var hoursPicker: some View {
        SegmentedChoiceRow(
            title: "patch.hours", selection: $viewModel.draft.observedHours, options: PatchTest.observationOptions,
            label: { duration($0) }, identifier: "patch.hoursPicker"
        )
    }

    /// "Check later" and three results: a new test starts on "Check later" (#23), never on a result she did not pick
    /// (CLI-05). "Check later" says when the test is ready: that time, not the reminder's, which quiet hours can move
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

    /// One tap fills the field, as a checked list (D274); the field stays free for anything else.
    @ViewBuilder
    private func chips(_ values: [String], selection: Binding<String>, id: String) -> some View {
        if !values.isEmpty {
            InlineChoiceList(
                options: values.enumerated().map { PatchSuggestion(id: $0.offset, words: $0.element) },
                isSelected: { selection.wrappedValue == $0.words }, title: { Text(verbatim: $0.words) },
                identifier: { "\(id).\($0.id)" }, onSelect: { selection.wrappedValue = $0.words }
            )
        }
    }

    /// "24 hr": the hours the skin was watched, in the reader's language.
    private func duration(_ hours: Int) -> String {
        formatters.duration(minutes: hours * 60)
    }

    private struct PatchSuggestion: Identifiable {
        let id: Int
        let words: String
    }
}
