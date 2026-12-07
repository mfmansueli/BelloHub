//
//  VaultKeyCheckServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// The owner's iPhone 15 Pro (2026-12-07): her clients arrived from iCloud sealed with her other iPhone's key, and this
/// iPhone held a different one. These run the real store and the real cipher: one store, written with one key and read
/// with another, as the two iPhones did.
@Suite("VaultKeyCheckService")
@MainActor
struct VaultKeyCheckServiceTests {
    private let herKey = SymmetricKey(size: .bits256)
    private let otherKey = SymmetricKey(size: .bits256)

    /// A repository over `container` that seals and opens with `key`.
    private func makeRepository(_ container: ModelContainer, key: SymmetricKey) -> SwiftDataClientRecordRepository {
        SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: key)),
            clock: { TestClock.now }, zoneEraser: FakeZoneEraser()
        )
    }

    private func makeClient(_ name: String) -> Client {
        Client(name: name, phoneE164: "+5511987654321", createdAt: TestClock.now, allergies: ["Latex"])
    }

    @Test("Clients sealed with another iPhone's key: the key does not open the vault, and her list cannot be read")
    func otherKey() async throws {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        try await makeRepository(container, key: otherKey).save(makeClient("Ana"))
        let here = makeRepository(container, key: herKey)

        let opens = await VaultKeyCheckService(vault: VaultService(repository: here)).keyOpensVault()

        #expect(!opens)
        await #expect(throws: VaultRepositoryError.unreadable) { try await here.allClients() }
    }

    @Test("The key that sealed her clients opens the vault")
    func sameKey() async throws {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        let repository = makeRepository(container, key: herKey)
        try await repository.save(makeClient("Ana"))

        #expect(await VaultKeyCheckService(vault: VaultService(repository: repository)).keyOpensVault())
    }

    @Test("One client the key opens is enough: a single damaged or foreign record never reads as a wrong key")
    func mixedVault() async throws {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        try await makeRepository(container, key: otherKey).save(makeClient("Ana"))
        let repository = makeRepository(container, key: herKey)
        try await repository.save(makeClient("Bia"))

        #expect(await VaultKeyCheckService(vault: VaultService(repository: repository)).keyOpensVault())
    }

    @Test("An empty vault, or a store that is not open, is not a key problem")
    func nothingToCheck() async throws {
        let empty = makeRepository(try VaultContainerFactory.make(storage: .inMemory), key: herKey)

        #expect(await VaultKeyCheckService(vault: VaultService(repository: empty)).keyOpensVault())
        #expect(await VaultKeyCheckService(vault: VaultService(repository: nil)).keyOpensVault())
    }

    // MARK: - Continue without them (D201)

    @Test("Continue without them: this key is remembered, her lists leave the sealed records out, and they are kept")
    func continueWithThisKey() async throws {
        let suite = "test.keycheck.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let keys = KeyManager(store: InMemoryKeyStore(seed: Data(repeating: 3, count: 16)))
        try keys.prepare(createIfMissing: false)
        let container = try VaultContainerFactory.make(storage: .inMemory)
        try await makeRepository(container, key: otherKey).save(makeClient("Ana"))
        let here = SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: keys.keyProvider), clock: { TestClock.now },
            zoneEraser: FakeZoneEraser()
        )
        let check = VaultKeyCheckService(vault: VaultService(repository: here), keys: keys, defaults: defaults)
        #expect(await !check.keyOpensVault())

        check.acceptCurrentKey()

        #expect(await check.keyOpensVault())
        #expect(try await here.allClients().isEmpty, "Ana is left out, not an error")
        try await here.save(makeClient("Bia"))
        #expect(try await here.allClients().map(\.name) == ["Bia"])
        let withHerOtherKey = try await makeRepository(container, key: otherKey).allClients().map(\.name)
        #expect(withHerOtherKey == ["Ana"], "Ana stays in the vault, sealed, and opens with the key that sealed her")
    }

    @Test("A key chosen before is not this one: a key restored from other words is judged again")
    func acceptedKeyIsThatKeyOnly() async throws {
        let suite = "test.keycheck.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let keys = KeyManager(store: InMemoryKeyStore(seed: Data(repeating: 3, count: 16)))
        try keys.prepare(createIfMissing: false)
        let container = try VaultContainerFactory.make(storage: .inMemory)
        try await makeRepository(container, key: otherKey).save(makeClient("Ana"))
        let here = SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: keys.keyProvider), clock: { TestClock.now },
            zoneEraser: FakeZoneEraser()
        )
        let check = VaultKeyCheckService(vault: VaultService(repository: here), keys: keys, defaults: defaults)
        defaults.set("another-key", forKey: DefaultsKey.acceptedVaultKey)

        #expect(await !check.keyOpensVault())
        await #expect(throws: VaultRepositoryError.unreadable) { try await here.allClients() }
    }
}
