//
//  AddOnEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet for one add-on (canvas A1): "New add-on" (name, extra price, extra time, what it shows with) or an existing
/// one (change it or delete it), opened from the Add-ons block of Services or from Add › New add-on. An add-on has a
/// free extra price and no ways of showing it, so it keeps one optional field instead of the price card; under the card
/// one line says how it reads on her page ("On your page: Henna · +15 min · +$25 · with Brows"), the same words as its
/// row in the list. Save in the corner, over the mist. The name and the price are checked while she types by the same
/// rule that decides on save (`AddOnRules`).
///
/// Identifiers: `addOnEditor.nameField`, `.priceField`, `.minutesMenu`, `.showsWithRow`, `.onPage`, `.nameError`,
/// `.priceError`, `.cancelButton`, `.discardButton`, `.saveButton`, `.deleteButton`, `.deleteConfirmButton`,
/// `.saveError`.
struct AddOnEditorSheet: View {
    let mode: AddOnEditorMode
    let viewModel: AddOnsViewModel
    let formatters: Formatters

    @State private var draft: AddOnDraft
    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: AddOnDraft
    @State private var asksDiscard = false
    @State private var isSaving = false
    @State private var pendingDeletion: AddOn?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    init(mode: AddOnEditorMode, viewModel: AddOnsViewModel, formatters: Formatters) {
        self.mode = mode
        self.viewModel = viewModel
        self.formatters = formatters
        let start = viewModel.draft(for: mode.addOn)
        initialDraft = start
        _draft = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("addOnEditor.saveError")
                    }
                    fields
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        showsWith
                        Text(verbatim: onPage).font(Typography.meta).foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.updatesFrequently)
                            .accessibilityIdentifier("addOnEditor.onPage")
                    }
                    if let addOn = mode.addOn { deleteButton(for: addOn) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .environment(\.isOnMist, true)
            .background { MistBackdrop() }
            .navigationTitle(Text(mode.addOn == nil ? "addOns.editor.addTitle" : "addOns.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .onSubmit { if canSave { save() } }
            .onAppear { isFocused = mode.addOn == nil }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // Its host makes "Add-on saved" wait until the sheet has closed, so it lands on the list.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != initialDraft)
    }

    // MARK: - Parts

    /// "Shows with" (D190): every service, or the categories and services she ticks.
    private var showsWith: some View {
        ChoiceLink(
            title: LocalizedStringResource("addOns.showsWith"), value: showsWithSummary,
            identifier: "addOnEditor.showsWithRow"
        ) { AddOnShowsWithList(draft: $draft, services: viewModel.services) }
        .belloCard(cornerRadius: Radius.tile)
    }

    private var names: [String] {
        AddOnRules.showsWithNames(categories: draft.categories, serviceIDs: draft.serviceIDs, among: viewModel.services)
    }

    /// "Every service", or the names she ticked ("Face, Waxing, Brow tint").
    private var showsWithSummary: String {
        guard !names.isEmpty else { return LocalizedStringResource("addOns.showsWith.every").resolved(in: locale) }
        return names.formatted(.list(type: .and).locale(locale))
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                LabeledFieldRow(label: "onb.service.name") {
                    TextField(text: $draft.name, prompt: .prompt("addOns.editor.namePrompt")) {
                        Text("onb.service.name")
                    }
                    .focused($isFocused)
                    .accessibilityIdentifier("addOnEditor.nameField")
                }
                LabeledFieldRow(label: "addOns.editor.price") {
                    PriceField(
                        text: $draft.priceText, label: "addOns.editor.price",
                        prompt: Text.prompt(verbatim: formatters.moneyTotal(0)), isInvalid: isPriceInvalid
                    )
                    .accessibilityIdentifier("addOnEditor.priceField")
                }
                LabeledFieldRow(label: "addOns.editor.extraTime") {
                    MenuRow(
                        title: "addOns.editor.extraTime", selection: $draft.minutes, value: extra(draft.minutes),
                        showsTitle: false
                    ) {
                        ForEach(AddOnRules.minuteOptions(including: draft.minutes), id: \.self) { minutes in
                            Text(spoken: extra(minutes), locale: locale).tag(minutes)
                        }
                    }
                    .accessibilityIdentifier("addOnEditor.minutesMenu")
                }
            }
            if let nameError {
                Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("addOnEditor.nameError")
            }
            if isPriceInvalid {
                Text("services.editor.priceInvalid").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("addOnEditor.priceError")
            }
        }
    }

    private func deleteButton(for addOn: AddOn) -> some View {
        Button(role: .destructive) { pendingDeletion = addOn } label: { Text("addOns.editor.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("addOnEditor.deleteButton")
            .addOnDeletionDialog($pendingDeletion, identifier: "addOnEditor.deleteConfirmButton", onConfirm: delete)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel, action: cancel)
                .accessibilityIdentifier("addOnEditor.cancelButton")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "addOnEditor.discardButton", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("services.editor.saveAction"), action: save)
                .disabled(!canSave || isSaving)
                .accessibilityIdentifier("addOnEditor.saveButton")
        }
    }

    // MARK: - Rules

    private var issues: [AddOnFormIssue] { viewModel.issues(in: draft, editing: mode.addOn?.id) }

    private var canSave: Bool { issues.isEmpty }

    private var isPriceInvalid: Bool { issues.contains(.priceInvalid) }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        if issues.contains(.nameTaken) { return "addOns.error.nameTaken" }
        if issues.contains(.nameTooLong) { return "services.error.nameTooLong" }
        return nil
    }

    // MARK: - Text

    private func extra(_ minutes: Int) -> String {
        String(localized: LocalizedStringResource(
            "addOns.row.extra", defaultValue: "+\(formatters.minutes(minutes))"
        ).localized(in: locale))
    }

    /// "On your page: Henna · +15 min · +$25 · with Brows" (A1), the row's words with the name she is typing.
    private var onPage: String {
        let words = AddOnLine.words(
            name: draft.name.trimmingCharacters(in: .whitespacesAndNewlines), minutes: draft.minutes,
            price: PriceInput(draft.priceText, locale: locale).amount, showsWith: names, formatters: formatters,
            locale: locale
        )
        return LocalizedStringResource("addOns.editor.onPage", defaultValue: "On your page: \(words)")
            .resolved(in: locale)
    }

    // MARK: - Actions

    private func cancel() {
        if draft != initialDraft { asksDiscard = true } else { dismiss() }
    }

    private func save() {
        guard canSave, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.save(draft, editing: mode.addOn)
            isSaving = false
            if saved { dismiss() }
        }
    }

    private func delete(_ addOn: AddOn) {
        Task {
            if await viewModel.delete(addOn, inEditor: true) { dismiss() }
        }
    }
}
