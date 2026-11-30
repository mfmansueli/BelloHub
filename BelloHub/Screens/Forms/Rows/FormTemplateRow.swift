//
//  FormTemplateRow.swift
//  BelloHub
//

import SwiftUI

/// A template of her profession in the library: its name, "3 questions · no points", and "Use" (with the Pro badge
/// when she has no plan). The whole row is the button; "Use" is its word, under the title so it never squeezes the
/// name in a long language.
struct FormTemplateRow: View {
    let template: FormTemplate
    let needsPro: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(title: Text(verbatim: template.form.title)) {
            IconTile(icon: .document, tint: .neutral)
        } details: {
            Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
        } badges: {
            Text("forms.template.use")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.roseText)
            if needsPro {
                LabelBadge(text: Text("forms.pro.badge"))
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
