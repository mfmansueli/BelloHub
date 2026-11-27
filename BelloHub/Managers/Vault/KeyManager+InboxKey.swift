//
//  KeyManager+InboxKey.swift
//  BelloHub
//

import CryptoKit

extension KeyManager: InboxKeyProviding {
    /// The key of the current generation (`inboxGeneration`, 1 until she replaces it).
    func currentInboxPublicKey() throws -> InboxPublicKey {
        InboxPublicKey(publicKey: try inboxPrivateKey(generation: inboxGeneration).publicKey)
    }
}

extension KeyManager: InboxKeyOpening {
    /// How many generations past the current one an envelope may be addressed to: another iPhone of hers may have
    /// replaced the key before its new generation reached this one through the Keychain.
    static let inboxGenerationLookahead = 3

    /// Every generation up to the current one still opens (an envelope sealed before a replacement), and the
    /// lookahead.
    var searchedInboxGenerations: ClosedRange<Int> {
        KeyRotationPlan.firstGeneration...(inboxGeneration + Self.inboxGenerationLookahead)
    }

    func inboxPrivateKey(forKeyID keyId: String) throws -> Curve25519.KeyAgreement.PrivateKey? {
        try inboxGeneration(forKeyID: keyId).map { try inboxPrivateKey(generation: $0) }
    }
}

extension KeyManager: InboxKeyRotating {
    func replacementInboxKey() throws -> InboxKeyReplacement {
        let next = KeyRotationPlan(currentGeneration: inboxGeneration).rotated().currentGeneration
        return InboxKeyReplacement(
            generation: next, key: InboxPublicKey(publicKey: try inboxPrivateKey(generation: next).publicKey)
        )
    }

    func inboxGeneration(forKeyID keyId: String) throws -> Int? {
        for generation in searchedInboxGenerations {
            let key = try inboxPrivateKey(generation: generation)
            if KeyDerivation.keyID(forPublicKey: key.publicKey.rawRepresentation) == keyId { return generation }
        }
        return nil
    }
}
