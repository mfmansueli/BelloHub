//
//  FormComparisonGap.swift
//  BelloHub
//

/// Why an answer has nothing to compare with, so the screen says it instead of hiding the comparison.
enum FormComparisonGap: Equatable, Sendable {
    /// The client's first answer to this form.
    case firstAnswer
    /// The earlier answers are to versions with none of these questions.
    case otherQuestions
}
