//
//  FormTemplateRow.swift
//  BelloHub
//

import SwiftUI

/// A template of her profession in the library: its name, "3 questions · no points", and "Use" at its end (with the
/// Pro badge when she has no plan). The whole row is the button.
struct FormTemplateRow: View {
    let template: FormTemplate
    let needsPro: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        RowWithEnd(title: template.form.title, leadingWidth: IconTile.side + Spacing.row) {
            ListRowContent(title: Text(verbatim: template.form.title)) {
                IconTile(icon: .document, tint: .peach)
            } details: {
                Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
            }
        } end: {
            HStack(spacing: Spacing.xs) {
                LabelBadge(text: Text("forms.template.use"))
                if needsPro { LabelBadge(text: Text("forms.pro.badge"), tint: .neutral, icon: .lock) }
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
