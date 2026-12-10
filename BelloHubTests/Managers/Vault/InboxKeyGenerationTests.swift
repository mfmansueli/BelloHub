//
//  InboxKeyGenerationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import Testing

/// Replacing the form key (docs/BREACH-PLAN.md section 4, docs/06 section 4.3): the current generation is stored next
/// to the seed, the replacement is the next generation, and every earlier generation still opens its envelopes.
@MainActor
@Suite("KeyManager: inbox key generations")
struct InboxKeyGenerationTests {
    private func makeManager(store: InMemoryKeyStore = InMemoryKeyStore(seed: VaultVectors.entropy)) throws
        -> KeyManager {
        let manager = KeyManager(store: store)
        try manager.prepare(createIfMissing: false)
        return manager
    }

    private func publicKey(_ manager: KeyManager, generation: Int) throws -> InboxPublicKey {
        InboxPublicKey(publicKey: try manager.inboxPrivateKey(generation: generation).publicKey)
    }

    @Test("Before any replacement the booking page uses generation 1")
    func startsAtOne() throws {
        let manager = try makeManager()

        #expect(manager.inboxGeneration == 1)
        #expect(try manager.currentInboxPublicKey() == publicKey(manager, generation: 1))
    }

    @Test("The replacement is the next generation and changes nothing until it is adopted")
    func replacementIsNextGeneration() throws {
        let manager = try makeManager()

        let replacement = try manager.replacementInboxKey()

        #expect(replacement.generation == 2)
        #expect(replacement.key == (try publicKey(manager, generation: 2)))
        #expect(manager.inboxGeneration == 1)
        #expect(try manager.currentInboxPublicKey() == publicKey(manager, generation: 1))
    }

    @Test("An adopted generation is stored with the seed and is still current after a relaunch")
    func adoptedGenerationIsKept() throws {
        let store = InMemoryKeyStore(seed: VaultVectors.entropy)
        let manager = try makeManager(store: store)

        try manager.adoptInboxGeneration(2)

        #expect(manager.inboxGeneration == 2)
        #expect(try store.loadInboxGeneration() == 2)
        let relaunched = try makeManager(store: store)
        #expect(relaunched.inboxGeneration == 2)
        #expect(try relaunched.currentInboxPublicKey() == publicKey(manager, generation: 2))
    }

    @Test("Forms sealed to an earlier generation, or to one a little ahead, still find their key")
    func earlierAndLookaheadGenerationsOpen() throws {
        let manager = try makeManager()
        try manager.adoptInboxGeneration(3)

        for generation in 1...(3 + KeyManager.inboxGenerationLookahead) {
            let keyID = try publicKey(manager, generation: generation).keyId
            #expect(try manager.inboxGeneration(forKeyID: keyID) == generation)
            #expect(try manager.inboxPrivateKey(forKeyID: keyID) != nil)
        }
        let beyond = try publicKey(manager, generation: 4 + KeyManager.inboxGenerationLookahead).keyId
        #expect(try manager.inboxGeneration(forKeyID: beyond) == nil)
        let stranger = InboxPublicKey(publicKey: Curve25519.KeyAgreement.PrivateKey().publicKey)
        #expect(try manager.inboxPrivateKey(forKeyID: stranger.keyId) == nil)
    }

    @Test("A generation below 1 is never stored")
    func neverBelowOne() throws {
        let store = InMemoryKeyStore(seed: VaultVectors.entropy)
        let manager = try makeManager(store: store)

        try manager.adoptInboxGeneration(0)

        #expect(manager.inboxGeneration == 1)
        #expect(try store.loadInboxGeneration() == 1)
    }

    @Test("Locked keys cannot make a replacement")
    func lockedHasNoReplacement() throws {
        let manager = try makeManager()
        manager.lock()

        #expect(throws: VaultError.locked) { _ = try manager.replacementInboxKey() }
    }

    @Test("Her seed arriving on an iPhone keeps the generation the store has, and deleting the seed forgets it")
    func arrivalAndDelete() throws {
        let store = InMemoryKeyStore(seed: VaultVectors.entropy)
        try store.saveInboxGeneration(4)
        let manager = KeyManager(store: store)

        try manager.prepare(createIfMissing: false)
        #expect(manager.inboxGeneration == 4)

        try store.deleteSeed()
        #expect(try store.loadInboxGeneration() == nil)
    }
}
