//
//  PublishingInboxKeyRotationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import Testing

/// "Replace form key" through the publisher (docs/BREACH-PLAN.md section 4, D51): the next generation goes to the
/// server marked as a compromise and becomes current only after the server took it; a page that already serves a later
/// generation of hers (replaced on another iPhone) makes that one current before the first publish.
@Suite("PublishingService: replacing the form key")
@MainActor
struct PublishingInboxKeyRotationTests {
    private let userID = PublishingRig.userID

    /// A source whose page carries the key manager's current key, like `VaultPublishingSource`.
    private final class KeyedSource: PublishingSource {
        let base: FakePublishingSource
        let keys: KeyManager

        init(base: FakePublishingSource, keys: KeyManager) {
            self.base = base
            self.keys = keys
        }

        func inputs(now: Date) async throws -> PublishInputs {
            var inputs = try await base.inputs(now: now)
            inputs.inboxKey = try keys.currentInboxPublicKey()
            return inputs
        }

        func changes() -> AsyncStream<Void> { base.changes() }
    }

    private func makeKeys() throws -> KeyManager {
        let keys = KeyManager(store: InMemoryKeyStore(seed: VaultVectors.entropy))
        try keys.prepare(createIfMissing: false)
        return keys
    }

    private func key(_ keys: KeyManager, _ generation: Int) throws -> InboxPublicKey {
        InboxPublicKey(publicKey: try keys.inboxPrivateKey(generation: generation).publicKey)
    }

    @Test("Replacing sends the next key as a compromise, then makes it current and publishes the page again")
    func replaceSendsNextKey() async throws {
        let keys = try makeKeys()
        let rig = PublishingRig(keys: keys)
        defer { rig.cleanUp() }
        rig.service.start(userID: userID)
        await rig.service.goOnlineAsync()
        #expect(await rig.repository.profiles.count == 1)

        let replaced = try await rig.service.replaceInboxKey()

        #expect(replaced == (try key(keys, 2)))
        #expect(await rig.repository.inboxKeys == [replaced])
        #expect(await rig.repository.compromisedFlags == [true])
        #expect(keys.inboxGeneration == 2)
        await rig.service.syncNow()
        #expect(await Wait.until { await rig.repository.profiles.count == 2 }, "the page is published again")
    }

    @Test("When the server cannot be reached nothing changes")
    func offlineChangesNothing() async throws {
        let keys = try makeKeys()
        let rig = PublishingRig(keys: keys)
        defer { rig.cleanUp() }
        await rig.repository.script("updateInboxKey", failures: [.unreachable])

        await #expect(throws: BookingRepositoryError.unreachable) { try await rig.service.replaceInboxKey() }

        #expect(keys.inboxGeneration == 1)
        #expect(try keys.currentInboxPublicKey() == key(keys, 1))
    }

    @Test("D201: with a key that opens none of her records, this iPhone neither publishes nor replaces the form key")
    func keyThatOpensNoneNeverReachesThePage() async throws {
        let keys = try makeKeys()
        let rig = PublishingRig(keys: keys)
        defer { rig.cleanUp() }
        rig.service.keyOpensNone = { true }
        rig.service.start(userID: userID)

        await rig.service.goOnlineAsync()
        await #expect(throws: PublishSourceError.locked) { try await rig.service.replaceInboxKey() }

        #expect(await rig.repository.profiles.isEmpty)
        #expect(await rig.repository.inboxKeys.isEmpty)
        #expect(keys.inboxGeneration == 1)
        #expect(rig.service.state == .error(.locked, wasOnline: false))
    }

    @Test("Without the keys (previews) there is nothing to replace")
    func noKeysIsLocked() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }

        await #expect(throws: PublishSourceError.locked) { try await rig.service.replaceInboxKey() }
        #expect(await rig.repository.inboxKeys.isEmpty)
    }

    @Test("A page serving a later key of hers makes that generation current before the first publish")
    func followsAReplacementMadeElsewhere() async throws {
        let keys = try makeKeys()
        let repository = FakeBookingRepository()
        await repository.setAccountSlug("maria")
        await repository.setServedKeyOverride(try key(keys, 3))
        let suite = "test.publishing.rotation.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defer { defaults.removePersistentDomain(forName: suite) }
        let service = PublishingService(
            repository: repository, source: KeyedSource(base: FakePublishingSource(), keys: keys), keys: keys,
            defaults: defaults, now: { TestClock.now }, debounce: .zero, retryDelays: [.zero], sleeper: { _ in }
        )
        defer { service.clear() }
        service.start(userID: userID)

        await service.goOnlineAsync()

        #expect(keys.inboxGeneration == 3)
        #expect(await repository.profiles.map(\.profile.inboxKey) == [try key(keys, 3)])
        #expect(service.state == .online)
    }

    @Test("A served key that is not hers is not adopted: the integrity check stops publishing")
    func strangerKeyIsNotAdopted() async throws {
        let keys = try makeKeys()
        let rig = PublishingRig(keys: keys)
        defer { rig.cleanUp() }
        await rig.repository.setAccountSlug("maria")
        await rig.repository.setServedKeyOverride(
            InboxPublicKey(publicKey: Curve25519.KeyAgreement.PrivateKey().publicKey)
        )
        rig.service.start(userID: userID)

        await rig.service.goOnlineAsync()

        #expect(keys.inboxGeneration == 1)
        #expect(rig.service.state == .error(.keyMismatch, wasOnline: false))
    }
}
