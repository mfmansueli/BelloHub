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

    var id: UUID { question.id }
}
