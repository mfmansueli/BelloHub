//
//  VaultSaveUndoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Vault: a save that failed", .serialized)
struct VaultSaveUndoTests {
    @Test("What could not be saved is not read back, and no later save stores it")
    func undone() async throws {
        let store = try await ReadOnlyVault.make { repository in
            try await repository.save(makeClient(id: makeID(1), name: "Ana"))
        }
        defer { store.remove() }
        var ana = try #require(try await store.repository.client(id: makeID(1)))
        ana.name = "Ana Maria"
        await #expect(throws: (any Error).self) { try await store.repository.save(ana) }
        await #expect(throws: (any Error).self) {
            try await store.repository.save(makeClient(id: makeID(2), name: "Bia"))
        }
        #expect(try await store.repository.client(id: makeID(1))?.name == "Ana")
        #expect(try await store.repository.client(id: makeID(2)) == nil)
    }
}
