//
//  FormImportQuestionRow.swift
//  BelloHub
//

import SwiftUI

/// One item read from her form in the review: its words, and under them how it is answered ("Yes or no", "One choice:
/// dry, oily, combination"), or that it is a section heading, and the paper's words it came from (F3c). When the import
/// was not sure of something it says so with a "Check this" badge and why (C7); a block only she fills says "Only you"
/// (C6); a photo request the import added says "Added". Tapping it opens the editor. Reads as one element.
struct FormImportQuestionRow: View {
    let item: FormImportQuestion
    let identifier: String
    let action: () -> Void
    @Environment(\.locale) private var locale

    private var question: CustomFormQuestion { item.question }

    var body: some View {
        Button(action: action) {
            ListRowContent(
                title: Text(verbatim: question.text),
                titleFont: question.kind == .section ? Typography.emphasis : Typography.bodyStrong,
                accessories: [.chevron]
            ) {
                Text(verbatim: FormImportWording.questionDetail(question, locale: locale))
                if let source = FormImportWording.paperSource(item) {
                    Text(source)
                }
                if let review = item.review {
                    Text(FormImportWording.reviewReason(review))
                }
            } badges: {
                if item.review != nil {
                    LabelBadge(text: Text("formImport.review.check"))
                }
                if question.isForProfessional {
                    LabelBadge(text: Text("formImport.review.professional"), isQuiet: true)
                }
                if item.isAddition {
                    LabelBadge(text: Text("formImport.review.added"), isQuiet: true)
                }
            }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("formImport.review.editHint"))
        .accessibilityIdentifier(identifier)
    }
}
