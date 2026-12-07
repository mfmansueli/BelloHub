//
//  FormAnswer.swift
//  BelloHub
//

import Foundation

/// The answer to one question of one version of her form. A question left blank has no answer.
struct FormAnswer: Hashable, Codable, Sendable {
    let questionID: UUID
    let value: FormAnswerValue
    /// The few words the client added after a choice that asks for details (form import fidelity, C3). Absent from the
    /// JSON when none, so every answer stored before reads the same.
    var details: String?

    init(questionID: UUID, value: FormAnswerValue, details: String? = nil) {
        self.questionID = questionID
        self.value = value
        self.details = details
    }
}
