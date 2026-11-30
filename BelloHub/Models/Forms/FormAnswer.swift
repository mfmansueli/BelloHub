//
//  FormAnswer.swift
//  BelloHub
//

import Foundation

/// The answer to one question of one version of her form. A question left blank has no answer.
struct FormAnswer: Hashable, Codable, Sendable {
    let questionID: UUID
    let value: FormAnswerValue
}
