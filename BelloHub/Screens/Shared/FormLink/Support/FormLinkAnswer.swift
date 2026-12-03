//
//  FormLinkAnswer.swift
//  BelloHub
//

import Foundation

/// The answer a link brought: an answer to one of her forms, or a health form.
struct FormLinkAnswer: Identifiable, Hashable, Sendable {
    let clientID: UUID
    let answerID: UUID
    let isHealth: Bool

    var id: UUID { answerID }
}
