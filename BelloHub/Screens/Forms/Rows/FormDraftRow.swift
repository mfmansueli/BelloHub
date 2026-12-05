//
//  FormDraftRow.swift
//  BelloHub
//

import SwiftUI

/// A form she is building and has never saved: where she stopped. It is not in the send sheet.
struct FormDraftRow: View {
    let draft: CustomFormDraft
    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(title: title) {
            IconTile(icon: .pencil, area: .forms)
        } details: {
            Text(spoken: stoppedAt, locale: locale)
        } badges: {
            LabelBadge(text: Text("forms.draft.badge"), isQuiet: true)
            // What a tap does: the words she looks for, the same on the menu.
            LabelBadge(text: Text("forms.draft.continue"))
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: Text {
        let name = draft.form.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? Text("forms.draft.untitled") : Text(verbatim: name)
    }

    private var stoppedAt: String {
        guard let number = CustomFormDraftRules.stoppedAt(draft) else {
            return LocalizedStringResource("forms.draft.noQuestions").resolved(in: locale)
        }
        return LocalizedStringResource("forms.draft.stoppedAt", defaultValue: "Stopped at question \(number)")
            .resolved(in: locale)
    }
}
