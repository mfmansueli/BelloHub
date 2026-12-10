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
        let start = mode.option.map { ServiceOptionDraft($0, locale: formatters.locale) }
        _draft = State(initialValue: start ?? ServiceOptionDraft())
    }

    private var issues: [ServiceOptionFormIssue] {
        ServiceOptionFormRules.issues(in: draft, among: options, editing: mode.option?.id, locale: locale)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    fields
                    if let nameError {
                        Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                            .accessibilityIdentifier("serviceOption.nameError")
                    }
                    if issues.contains(.priceInvalid) {
                        Text("services.editor.priceInvalid").font(Typography.footnote)
                            .foregroundStyle(Palette.coralText)
                            .accessibilityIdentifier("serviceOption.priceError")
                    }
                    Text("services.option.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    if mode.option != nil { deleteButton.padding(.top, Spacing.lg) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .environment(\.isOnMist, true)
            .background { MistBackdrop() }
            .navigationTitle(Text(mode.option == nil ? "services.option.addTitle" : "services.option.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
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
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { dismiss() }
                .accessibilityIdentifier("serviceOption.cancelButton")
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(
                title: Text(mode.option == nil ? "optionAdd.add" : "services.editor.saveAction"), action: save
            )
                .disabled(!issues.isEmpty)
                .accessibilityIdentifier("serviceOption.saveButton")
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
