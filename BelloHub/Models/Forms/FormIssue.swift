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

    /// Something that does not stop the save and that she should know before she sends.
    enum Caution: Hashable, Sendable {
        /// The form adds up points and no answer gives any.
        case noPoints
        /// A range no combination of answers lands in.
        case emptyRange
    }

    case noTitle
    case noQuestions
    case tooManyQuestions
    case noIndicator
    /// Photos and files asked for add up to more than `FormRequestRules.maxItemsPerForm`.
    case tooManyItems
    /// A consent with no words yet.
    case noConsentText
    /// A consent longer than `FormConsentText.maxCharacters`.
    case consentTooLong
    case question(UUID, QuestionProblem)
    case indicator(UUID, IndicatorProblem)
}
