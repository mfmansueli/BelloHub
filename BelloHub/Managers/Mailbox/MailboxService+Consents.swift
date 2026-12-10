//
//  MailboxService+Consents.swift
//  BelloHub
//

import Foundation

/// A consent signed by link (D188 G, D191; the booking page never asks for one, D235): filed into the client the link
/// was made for, as a signed record that keeps
/// the version and hash of the words she saw, the name, the guardian, the drawing and the selfie, sealed in the vault.
/// The status sets itself, and no Alert rings: a signature is done, not something to check ([[notice-levels]]). The
/// server's push was already generic ("A client signed a consent").
extension MailboxService {
    func processConsentSignature(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? ConsentSignaturePayload.decode(plaintext) else { return record(item, .badPayload) }
        guard vault.repository != nil else { return }
        await fileLinkConsent(payload, linkID: payload.linkID, item: item)
    }

    private func fileLinkConsent(_ payload: ConsentSignaturePayload, linkID: UUID, item: MailboxItem) async {
        guard let repository = vault.repository else { return }
        // SEC-03: only through the link the server bound the item to, which only her vault ties to a client.
        guard let link = await link(for: item, payloadLinkID: linkID.uuidString) else {
            return record(item, .unmatched)
        }
        if let forms, forms.version(payload.version, of: payload.consentID) == nil { try? await forms.load() }
        guard let form = forms?.version(payload.version, of: payload.consentID) else {
            // Her other iPhone made this version and the vault has not brought it yet: it waits, retried every sync.
            return record(item, .unmatched)
        }
        let consent: ConsentRecord
        do {
            consent = try ConsentLinkFiling.record(from: payload, link: link, form: form, receivedAt: currentDate())
        } catch {
            return record(item, error == .otherConsent ? .unmatched : .badPayload)
        }
        do {
            try await repository.save(consent)
            try await answer(link, with: consent.id, at: consent.signedAt ?? consent.createdAt)
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            formLinkAnswered?()
        } catch {
            report(error)
        }
    }

}
