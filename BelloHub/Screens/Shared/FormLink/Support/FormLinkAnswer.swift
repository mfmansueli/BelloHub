//
//  FormLinkAnswer.swift
//  BelloHub
//

import Foundation

/// The answer a link brought: an answer to one of her forms, a health form, or a signed consent (D188 G).
struct FormLinkAnswer: Identifiable, Hashable, Sendable {
    let clientID: UUID
    let answerID: UUID
    let isHealth: Bool
    var isConsent = false

    var id: UUID { answerID }
}
