//
//  AnswerToReviewTarget.swift
//  BelloHub
//

import Foundation

/// What a row of Alerts' "Answers to review" opens (P6, F12).
enum AnswerToReviewTarget: Equatable, Sendable {
    /// The review of an answer to her own form.
    case answer(responseID: UUID)
    /// A health form's answers; `itemID` is the mailbox item it came in.
    case healthForm(itemID: String, formID: UUID)
    /// The signed copy of a consent signed by link (D231), which marks it seen.
    case consent(consentID: UUID, kind: ConsentKind)
}
