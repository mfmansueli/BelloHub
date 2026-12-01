//
//  SavedAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One answer of a "Respostas salvas" list: the words and, once counted, how many records use them. The label of a
/// `Button` that opens the edit sheet; the caller gives that the identifier.
struct SavedAnswerRow: View {
    let name: String
    /// "Usada em 2 registros"; nil while the count is not known.
    let detail: String?

    var body: some View {
        ListRowContent(title: Text(verbatim: name), accessories: [.chevron]) {
            if let detail { Text(verbatim: detail) }
        }
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: Spacing.touchTarget + Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        SavedAnswerRow(name: "Niacinamida", detail: "Usada em 1 registro")
        SavedAnswerRow(name: "Ácido hialurônico", detail: nil)
    }
}
