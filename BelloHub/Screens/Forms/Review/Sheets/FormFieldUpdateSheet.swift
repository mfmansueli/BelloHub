//
//  FormFieldUpdateSheet.swift
//  BelloHub
//

import SwiftUI

/// "Update a field" from a client's answer (FORMS-C, D133), on KIT-1's `ChangeConfirmSheet`: she picks one of her
/// client record fields (MORE-1, D130), writes the new value with the visit form's own control for that kind of
/// answer, checks the before → after, and confirms. "Where it came from" lists the client's answers under it, so she
/// copies her words from them; nothing changes until she confirms, and the answer keeps the trail (what it said
/// before). With no client fields yet, the sheet says where to make them.
struct FormFieldUpdateSheet: View {
    let rows: [ClientFieldRows.Row]
    let source: [FormReviewContent.AnswerRow]
    let isSaving: Bool
    /// Saves; true when it was kept, and the sheet closes.
    let onSave: (ClientFieldRows.Row, String) async -> Bool
    let onClose: () -> Void

    @State private var selectedKey: String?
    @State private var value = ""
    @Environment(\.locale) private var locale

    private var selected: ClientFieldRows.Row? {
        rows.first { $0.key == selectedKey } ?? rows.first
    }

    var body: some View {
        ChangeConfirmSheet(
            title: "formReview.update.title", label: nil, before: beforeText, after: afterText,
            confirmTitle: confirmTitle, confirmIdentifier: "formReview.update.confirm", isSaving: isSaving,
            canConfirm: selected != nil, onConfirm: save, onClose: onClose
        ) {
            if rows.isEmpty {
                InlineNotice(
                    style: .info, title: "formReview.update.noFields", message: "formReview.update.noFieldsHint"
                )
                    .accessibilityIdentifier("formReview.update.noFields")
            } else {
                fieldPicker
                if let row = selected {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("formReview.update.value")
                            .font(Typography.metaStrong)
                            .foregroundStyle(Palette.ink2)
                            .accessibilityAddTraits(.isHeader)
                        TreatmentFieldInput(
                            field: ClientFieldRows.formField(for: row), value: $value, idPrefix: "formReview.update"
                        )
                        .id(row.key)
                    }
                }
                if !source.isEmpty { sourceList }
            }
        }
        .onAppear { choose(selected) }
        .presentationDetents([.large])
    }

    // MARK: - Sections

    private var fieldPicker: some View {
        ChoiceChips(
            title: "formReview.update.field", options: rows.map(\.key),
            isSelected: { $0 == selected?.key },
            label: { key in rows.first { $0.key == key }?.name ?? key },
            identifier: { "formReview.update.field.\($0)" },
            onSelect: { key in choose(rows.first { $0.key == key }) }
        )
    }

    private var sourceList: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("formReview.update.source")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FormAnswersCard(rows: source)
        }
    }

    // MARK: - Words

    private var beforeText: String? {
        selected?.entry.map { RecordEntryText.text($0, formatters: formatters, locale: locale) }
    }

    private var afterText: String {
        guard let row = selected else { return "" }
        let entry = ClientFieldRows.entry(for: row, value: value)
        return entry.value.isEmpty ? "" : RecordEntryText.text(entry, formatters: formatters, locale: locale)
    }

    /// "Update Allergies"; with no field to choose, the sheet's own "Update field": an empty name left German with a
    /// lowercase "aktualisieren" alone on the button (D139g).
    private var confirmTitle: Text {
        guard let field = selected?.name, !field.isEmpty else { return Text("formReview.update.title") }
        return Text(LocalizedStringResource("formReview.update.confirm", defaultValue: "Update \(field)"))
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: "USD")
    }

    // MARK: - Actions

    private func choose(_ row: ClientFieldRows.Row?) {
        selectedKey = row?.key
        value = row?.entry?.value ?? ""
    }

    private func save() {
        guard let row = selected else { return }
        Task {
            if await onSave(row, value) { onClose() }
        }
    }
}
