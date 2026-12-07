//
//  HealthForm.swift
//  BelloHub
//

import Foundation

/// A client's health history and the version of the form it answers. Arrives from the sealed mailbox (the client
/// filled it in her browser) or is entered by the professional. No consent text, agreement or signature travels
/// with it (D55): the answers and, for someone under 18, the young person's name. Everything below
/// `importedFromItemID` is encrypted at rest.
struct HealthForm: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    var formVersion: Int
    var filledBy: HealthFiller
    var isForMinor: Bool
    var signedAt: Date?
    /// The mailbox item this came from, so importing the same envelope twice never duplicates it.
    var importedFromItemID: String?

    // Encrypted at rest.
    var answers: [String: HealthAnswer]
    var minorName: String?
    /// What the client wrote under a yes whose question asks for details (12.2, D198), by question key. Nil in forms
    /// stored before it, and when she wrote none.
    var details: [String: String]?
}
