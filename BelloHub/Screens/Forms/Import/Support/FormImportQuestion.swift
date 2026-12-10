//
//  FormImportQuestion.swift
//  BelloHub
//

import Foundation

/// One question read from her form, with the line it came from, so the review can say "From line 2" and the AI's
/// guess can be checked against what the paper said.
struct FormImportQuestion: Identifiable, Hashable, Sendable {
    var question: CustomFormQuestion
    /// 1-based, in the order the lines were read.
    let line: Int
    /// The line as it was read.
    let source: String
    /// The page it is on, 1-based, when the document has pages.
    var page: Int?
    /// Set when the import kept it but could not be sure of something (C7): the review shows "Review this".
    var review: FormImportReview?
    /// Not one of the document's questions but added from its words: a photo request offered by "Do you have photos
    /// from before?" or by a drawing. Not counted as one of the document's questions.
    var isAddition: Bool
    /// Vision was not sure of its words (`FormLayout.lowConfidence`): the model may not make it a heading or leave it
    /// out; it stays a question to check.
    var isMisread = false
    /// Where its options were read when not in its own lines: the header of the table it is a row of.
    var optionsSource: String?

    init(
        question: CustomFormQuestion, line: Int, source: String, page: Int? = nil,
        review: FormImportReview? = nil, isAddition: Bool = false
    ) {
        self.question = question
        self.line = line
        self.source = source
        self.page = page
        self.review = review
        self.isAddition = isAddition
    }

    var id: UUID { question.id }
}
