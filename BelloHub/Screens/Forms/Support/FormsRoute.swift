//
//  FormsRoute.swift
//  BelloHub
//

import Foundation

/// The screens reached from the forms library, pushed on whatever stack it is in.
enum FormsRoute: Hashable, Sendable {
    /// A saved form's own page.
    case page(formID: UUID)
    case review(clientID: UUID, responseID: UUID)
    case archived
    /// The health form's detail (A19-detalhe): Send, and "Questions you ask" one step in.
    case healthDetail
    /// "Questions you ask" (A19a): the topics with their switches, her own questions and how often to ask again.
    case health
    /// A24b (D228): who signed which version of one of her consents.
    case consentVersions(formID: UUID)
}
