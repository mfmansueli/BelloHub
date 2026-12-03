//
//  FormsRoute.swift
//  BelloHub
//

import Foundation

/// The screens reached from the forms library, pushed on whatever stack it is in.
enum FormsRoute: Hashable, Sendable {
    /// A saved form's own page.
    case page(formID: UUID)
    case responses(formID: UUID)
    case links(formID: UUID)
    case review(clientID: UUID, responseID: UUID)
    case archived
    case health
}
