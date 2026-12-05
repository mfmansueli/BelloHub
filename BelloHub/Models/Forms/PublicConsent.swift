//
//  PublicConsent.swift
//  BelloHub
//

import Foundation

/// What the client's page gets for a consent by link (D188, G3; forms-link-contract.md): her title, her words, the
/// version and hash of those words, and whether a selfie is asked (D191). Nothing else of the form travels. The page
/// echoes `version` and `textHash` in the sealed signature (`ConsentSignaturePayload`). The JSON keys are the wire.
struct PublicConsent: Hashable, Codable, Sendable {
    let consentID: UUID
    let version: Int
    let title: String
    let text: String
    let textHash: String
    let asksSelfie: Bool

    /// Nil for a form that is not a consent, or a consent with no words yet.
    init?(_ form: CustomForm) {
        guard form.kind == .consent, let consent = form.consent, !consent.isEmpty else { return nil }
        consentID = form.formID
        version = form.version
        title = form.title
        text = consent.text
        textHash = consent.hash
        asksSelfie = consent.asksSelfie
    }
}
