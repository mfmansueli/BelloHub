//
//  MailboxItemOpener.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// Opens the envelope of one mailbox item with the inbox key its `keyId` names (`MailboxService` is its only user).
/// Separate from `EnvelopeOpener`, which is the pure HPKE step: this one also knows the keys and what each failure
/// means for the inbox.
@MainActor
struct MailboxItemOpener {
    /// Why an envelope did not open, as the inbox remembers it (`UndecryptableItem`).
    struct Failure: Error, Equatable {
        let reason: UndecryptableItem.Reason
    }

    let keys: any InboxKeyOpening

    /// The plaintext of `item`'s envelope. Nil while the keys are locked (not a failure of the item: the next sync
    /// tries again); throws `Failure` when the envelope is not one the phone can open.
    func plaintext(of item: MailboxItem) throws(Failure) -> Data? {
        guard let envelope = item.envelope, envelope.itemId == item.id else { throw Failure(reason: .openFailed) }
        guard envelope.isSupported, envelope.mailboxKind != nil else { throw Failure(reason: .unsupported) }
        let privateKey: Curve25519.KeyAgreement.PrivateKey?
        do {
            privateKey = try keys.inboxPrivateKey(forKeyID: envelope.keyId)
        } catch {
            return nil
        }
        guard let privateKey else { throw Failure(reason: .unknownKey) }
        do {
            return try EnvelopeOpener.open(envelope, with: privateKey)
        } catch {
            throw Failure(reason: .openFailed)
        }
    }
}
