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

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("formRemember.now").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Text(verbatim: now).font(Typography.body).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formRemember.before")
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("formRemember.after").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                input.id(row.key)
            }
            StatusLine(text: Text(spoken: source, locale: locale), icon: .history)
                .accessibilityIdentifier("formRemember.source")
        }
    }

    /// Words grow with the text, so she reads all of it before saving; every other type keeps its own control.
    @ViewBuilder
    private var input: some View {
        let field = ClientFieldRows.formField(for: row)
        if field.input == .text {
            InlineTextField(
                text: $value, label: Text(verbatim: row.name), axis: .vertical, identifier: "formRemember.value"
            )
        } else {
            TreatmentFieldInput(
                field: field, value: $value, idPrefix: "formRemember.value", showsTitle: false, alwaysChips: true
            )
        }
    }
}
