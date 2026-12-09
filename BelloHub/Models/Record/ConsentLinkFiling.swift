//
//  ConsentLinkFiling.swift
//  BelloHub
//

import Foundation

/// How a consent signed by link becomes her record (D188 G5, D191), with no IO. The signature is filed only against
/// the link she made and the exact version of her words the client saw: the payload's consent, version and hash must
/// be the link's and the version's. Then the status sets itself: signed, on the day the client agreed, kept with the
/// name, the guardian, the drawing, the selfie, the initials and the image-use answer, sealed. Nothing for her to
/// check, so no Alert ([[notice-levels]]).
enum ConsentLinkFiling {
    enum Refusal: Error, Equatable {
        /// The signature names another consent or version than the link was made for.
        case otherConsent
        /// The version she has is not a consent, or has no words.
        case notAConsent
        /// The words the client saw are not this version's (their hash differs).
        case textChanged
    }

    /// The record for one signature. Its id is the link's: one link takes one signature (the server refuses a second),
    /// so filing it again, after a crash or from her other iPhone, writes the same record instead of a second one.
    static func record(
        from payload: ConsentSignaturePayload, link: FormLink, form: CustomForm, receivedAt: Date
    ) throws(Refusal) -> ConsentRecord {
        guard link.target == .custom(formID: payload.consentID, version: payload.version),
              form.formID == payload.consentID, form.version == payload.version
        else { throw .otherConsent }
        guard form.kind == .consent, let consent = form.consent, !consent.isEmpty else { throw .notAConsent }
        guard consent.hash == payload.textHash else { throw .textChanged }
        let signer = signer(of: payload)
        return ConsentRecord(
            id: link.id, clientID: link.clientID, kind: .treatment, isSigned: true,
            signedAt: payload.agreedAt ?? payload.submittedAt ?? receivedAt, createdAt: receivedAt,
            label: link.title.isEmpty ? form.title : link.title, source: .link, consentFormID: form.formID,
            textVersion: form.version, textHash: consent.hash, signedName: signer.name, guardian: signer.guardian,
            signature: payload.signature, initials: initials(of: payload, consent: consent),
            allowsImageUse: consent.imageUse == nil ? nil : payload.imageUse == true
        )
    }

    /// G7 (D200): the consent her booking page asked for after the health form. The words the client saw must be this
    /// version's (`textHash`); the id is the mailbox item's (`MailboxItemUUID`), so filing it again writes the same
    /// record. Labelled with her consent's title, signed on the day the client agreed.
    static func record(
        fromBooking payload: ConsentSignaturePayload, id: UUID, clientID: UUID, form: CustomForm, receivedAt: Date
    ) throws(Refusal) -> ConsentRecord {
        guard form.formID == payload.consentID, form.version == payload.version else { throw .otherConsent }
        guard form.kind == .consent, let consent = form.consent, !consent.isEmpty else { throw .notAConsent }
        guard consent.hash == payload.textHash else { throw .textChanged }
        let signer = signer(of: payload)
        return ConsentRecord(
            id: id, clientID: clientID, kind: .treatment, isSigned: true,
            signedAt: payload.agreedAt ?? payload.submittedAt ?? receivedAt, createdAt: receivedAt,
            label: form.title, source: .link, consentFormID: form.formID, textVersion: form.version,
            textHash: consent.hash, signedName: signer.name, guardian: signer.guardian, signature: payload.signature,
            initials: initials(of: payload, consent: consent),
            allowsImageUse: consent.imageUse == nil ? nil : payload.imageUse == true
        )
    }

    /// D227: the pages initialled that the document has; nil when the consent did not ask for initials. A page the
    /// client skipped stays missing in her record (the page asks for every one; the record keeps what arrived).
    static func initials(of payload: ConsentSignaturePayload, consent: FormConsentText) -> [ConsentInitial]? {
        guard consent.asksInitials, let pages = consent.attachment?.pages.count else { return nil }
        return payload.initials.filter { $0.page < pages }
    }

    /// Who signed (D17, D188 12.3): the client herself, or, for someone under 18, the guardian, whose name is then the
    /// signed name whatever else the page sent. A guardian with no name was refused when the payload was read.
    static func signer(of payload: ConsentSignaturePayload) -> (name: String, guardian: ConsentGuardian?) {
        guard let guardian = payload.guardian else { return (payload.signedName, nil) }
        return (guardian.name, guardian)
    }
}
