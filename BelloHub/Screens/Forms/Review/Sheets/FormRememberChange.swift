//
//  FormRememberChange.swift
//  BelloHub
//

import SwiftUI

/// What the chosen field says now, what it will say (editable before saving) and the answer it comes from.
struct FormRememberChange: View {
    let row: ClientFieldRows.Row
    @Binding var value: String
    let now: String
    let source: String

    @State private var isFocused = false
    @Environment(\.locale) private var locale

    private var field: TreatmentFormField { ClientFieldRows.formField(for: row) }

    private var isText: Bool { field.input == .text }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            BeforeAfterBoxes(
                beforeTitle: LocalizedStringResource("formRemember.now").resolved(in: locale), before: now,
                afterTitle: LocalizedStringResource("formRemember.after").resolved(in: locale),
                afterText: isText ? value : "", stacks: !isText, isFocused: isFocused,
                beforeIdentifier: "formRemember.before"
            ) {
                input.id(row.key)
            }
            StatusLine(text: Text(spoken: source, locale: locale), icon: .history)
                .accessibilityIdentifier("formRemember.source")
        }
    }

    /// Words grow with the text, so she reads all of it before saving; every other type keeps its own control, which
    /// needs the whole width.
    @ViewBuilder
    private var input: some View {
        if isText {
            InlineTextField(
                text: $value, label: Text(verbatim: row.name), axis: .vertical, style: .plain,
                font: Typography.metaStrong, identifier: "formRemember.value", onFocus: { isFocused = $0 }
            )
        } else {
            TreatmentFieldInput(
                field: field, value: $value, idPrefix: "formRemember.value", showsTitle: false, alwaysChips: true
            )
        }
    }
}
