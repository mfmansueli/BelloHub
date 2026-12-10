//
//  PublicConsent.swift
//  BelloHub
//

import Foundation

/// What the client's page gets for a consent by link (D188, G3, D227; forms-link-contract.md 7.6): her title, her
/// words, the version and the hash of everything signed, whether a selfie is asked (D191), and, when she set them, her
/// image-use words, her document's pages (by hash and size; the bytes go up once, `putConsentPages`) and whether every
/// page is initialled. Nothing else of the form travels. The page echoes `version` and `textHash` in the sealed
/// signature (`ConsentSignaturePayload`). The JSON keys are the wire; a nil field is left out.
struct PublicConsent: Hashable, Codable, Sendable {
    /// One page of her document, by hash and size.
    struct Page: Hashable, Codable, Sendable {
        let sha256: String
        let width: Int
        let height: Int
    }

    /// Her document as the page shows it: the pages in order.
    struct Document: Hashable, Codable, Sendable {
        let fileName: String?
        let pages: [Page]
    }

    let consentID: UUID
    let version: Int
    let title: String
    let text: String
    let textHash: String
    let asksSelfie: Bool
    let imageUse: String?
    /// Only with a document (the server refuses it otherwise).
    let asksInitials: Bool?
    let document: Document?

    /// Nil for a form that is not a consent, or a consent with no words and no document yet.
    init?(_ form: CustomForm) {
        guard form.kind == .consent, let consent = form.consent, !consent.isEmpty else { return nil }
        consentID = form.formID
        version = form.version
        title = form.title
        text = consent.text
        textHash = consent.hash
        asksSelfie = consent.asksSelfie
        imageUse = consent.imageUse
        asksInitials = consent.attachment == nil ? nil : consent.asksInitials
        document = consent.attachment.map { attachment in
            Document(
                fileName: ConsentPageRules.publishedFileName(attachment.fileName),
                pages: attachment.pages.map { Page(sha256: $0.sha256, width: $0.width, height: $0.height) }
            )
        }
    }
}
