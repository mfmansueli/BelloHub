//
//  FormLibraryRow.swift
//  BelloHub
//

import SwiftUI

/// One of her forms in the library: its questions, the answers received when they were counted, what waits for her, and
/// "Consent" on a consent by link (D188, A5). Its Send sits beside it, outside the row (`FormsLibraryList`).
struct FormLibraryRow: View {
    let form: CustomForm
    /// Nil when unknown: the row then says nothing about answers.
    let responses: Int?
    var toSee = 0
    /// Her plan ended: the row says she can only read it.
    var isReadOnly = false
    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(title: Text(verbatim: form.title)) {
            IconTile(icon: .document, area: .forms)
        } details: {
            Text(verbatim: FormsWording.librarySummary(form, responses: responses, locale: locale))
        } badges: {
            if form.kind == .consent { LabelBadge(text: Text("forms.row.consent"), isQuiet: true) }
            if toSee > 0 {
                StatusChip(text: Text(FormsWording.toSee(toSee)), style: StatusPalette.pending)
            }
            if isReadOnly {
                LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock)
                LabelBadge(text: Text("forms.row.readOnly"), isQuiet: true)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
