//
//  ServiceOptionSheet.swift
//  BelloHub
//

import SwiftUI

/// "New option" (D183): only a name, a length and a price, with Save in the corner like every editor (E8). Checked
/// while she types by the same rule that decides on Add (`ServiceOptionFormRules`), so a name another option has says
/// so under the field. An option she opens can be changed or removed. Nothing is stored here: the service form keeps
/// the options until she saves the service.
///
/// Identifiers: `serviceOption.nameField`, `.durationMenu`, `.priceField`, `.nameError`, `.priceError`,
/// `.cancelButton`, `.saveButton`, `.deleteButton`.
struct ServiceOptionSheet: View {
    let mode: ServiceOptionEditorMode
    /// Every option of the service, this one included when it is being changed.
    let options: [ServiceOption]
    /// How the service shows its price: under "On request" or "Don't show" the value is hers only (E8).
    let display: PriceDisplay
    let formatters: Formatters
    /// The service's options after the change.
    let onChange: ([ServiceOption]) -> Void

    @State private var draft: ServiceOptionDraft
    /// The option as it opened: Save waits for a change and Cancel asks before dropping one (D271).
    private let initialDraft: ServiceOptionDraft
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        mode: ServiceOptionEditorMode, options: [ServiceOption], display: PriceDisplay, formatters: Formatters,
        onChange: @escaping ([ServiceOption]) -> Void
    ) {
        self.mode = mode
        self.options = options
        self.display = display
        self.formatters = formatters
        self.onChange = onChange
        let start = mode.option.map { ServiceOptionDraft($0, locale: formatters.locale) } ?? ServiceOptionDraft()
        initialDraft = start
        _draft = State(initialValue: start)
    }

    private var issues: [ServiceOptionFormIssue] {
        ServiceOptionFormRules.issues(in: draft, among: options, editing: mode.option?.id, locale: locale)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    fields
                    Text("services.option.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    if mode.option != nil { deleteButton.padding(.top, Spacing.lg) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .screenMist()
            .navigationTitle(Text(mode.option == nil ? "services.option.addTitle" : "services.option.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                Text(mode.option == nil ? "optionAdd.add" : "common.save"), hasChanges: draft != initialDraft,
                canSave: issues.isEmpty, idPrefix: "serviceOption", onSave: save
            )
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Parts

    private var fields: some View {
        ListCard(dividerInset: Spacing.md) {
            LabeledFieldRow(label: "onb.service.name") {
                TextField(text: $draft.name, prompt: .prompt("services.option.namePrompt")) {
                    Text("onb.service.name")
                }
                .accessibilityIdentifier("serviceOption.nameField")
            }
            .fieldError(nameError, identifier: "serviceOption.nameError")
            LabeledFieldRow(label: "onb.service.duration") {
                MenuRow(
                    title: "onb.service.duration", selection: $draft.minutes,
                    value: formatters.minutes(draft.minutes), showsTitle: false
                ) {
                    ForEach(ServiceRules.durationOptions(including: draft.minutes), id: \.self) { minutes in
                        Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                    }
                }
                .accessibilityIdentifier("serviceOption.durationMenu")
            }
            LabeledFieldRow(label: priceLabel) {
                PriceField(
                    text: $draft.priceText, label: priceLabel, prompt: Text.prompt(verbatim: formatters.moneyTotal(0)),
                    isInvalid: issues.contains(.priceInvalid)
                )
                .accessibilityIdentifier("serviceOption.priceField")
            }
            .fieldError(
                issues.contains(.priceInvalid) ? "services.editor.priceInvalid" : nil,
                identifier: "serviceOption.priceError"
            )
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            if let id = mode.option?.id { onChange(ServiceOptionFormRules.removing(id, from: options)) }
            dismiss()
        } label: { Text("services.option.delete") }
        .buttonStyle(.belloDestructive)
        .accessibilityIdentifier("serviceOption.deleteButton")
    }

    /// "Price", or "Price, just for you (optional)" when the service never shows its value (E8).
    private var priceLabel: LocalizedStringKey {
        PriceCardRules.isJustForYou(display) ? "services.priceCard.priceJustForYou" : "services.priceCard.price"
    }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        if issues.contains(.nameTaken) { return "services.option.nameTaken" }
        if issues.contains(.nameTooLong) { return "services.error.nameTooLong" }
        return nil
    }

    private func save() {
        guard let saved = ServiceOptionFormRules.saving(
            draft, in: options, editing: mode.option?.id, locale: locale
        ) else { return }
        onChange(saved)
        dismiss()
    }
}
