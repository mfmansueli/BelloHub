//
//  FormIssue.swift
//  BelloHub
//

import Foundation

/// What stops one of her forms from being saved or sent (`CustomFormRules.saveIssues`). The builder
/// turns each into a line next to the question or indicator it names.
enum FormIssue: Hashable, Sendable {
    enum QuestionProblem: Hashable, Sendable {
        case noText
        /// A choice needs at least two answers.
        case tooFewOptions
        case tooManyOptions
        case repeatedOption
    }

    enum IndicatorProblem: Hashable, Sendable {
        case noName
        /// No range, a first range that does not start at 0, or two ranges out of order.
        case invalidRanges
        /// A range starts above the most the answers add up to, so nobody would land in it.
        case unreachableRange
    }

    case noTitle
    case noQuestions
    case tooManyQuestions
    case noIndicator
    case question(UUID, QuestionProblem)
    case indicator(UUID, IndicatorProblem)
}
