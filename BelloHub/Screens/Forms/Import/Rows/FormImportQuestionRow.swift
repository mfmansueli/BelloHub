//
//  FormImportQuestionRow.swift
//  BelloHub
//

import SwiftUI

/// One question read from her form in the review: its words, and under them how it is answered ("Yes or no", "One
/// choice: dry, oily, combination"). Tapping it opens the editor. Reads as one element.
struct FormImportQuestionRow: View {
    let question: CustomFormQuestion
    let identifier: String
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: question.text), accessories: [.chevron]) {
                Text(verbatim: FormImportWording.questionDetail(question, locale: locale))
            }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("formImport.review.editHint"))
        .accessibilityIdentifier(identifier)
    }
}
