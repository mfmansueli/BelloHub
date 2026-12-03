//
//  FormLibraryRow.swift
//  BelloHub
//

import SwiftUI

/// One of her forms in the library: its name, "5 questions · with points" and, once clients answered it, the count
/// of responses as a badge under the title (ListRowContent keeps every word whole).
struct FormLibraryRow: View {
    let form: CustomForm
    /// Nil when unknown: the row then says nothing about answers.
    let responses: Int?
    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(title: Text(verbatim: form.title), accessories: [.chevron]) {
            IconTile(icon: .document, tint: .peach)
        } details: {
            Text(verbatim: FormsWording.formSummary(form, locale: locale))
        } badges: {
            if let responses, responses > 0 {
                LabelBadge(text: Text(FormsWording.responses(responses)), tint: .neutral)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
