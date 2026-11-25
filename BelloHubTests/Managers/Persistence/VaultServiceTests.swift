//
//  VaultServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// ENTRY-08: a store that did not open at launch can be opened again from "Storage unavailable", and an open store is
/// never swapped.
@MainActor
@Suite("VaultService")
struct VaultServiceTests {
    final class Attempts {
        var count = 0
    }

    @Test("Try again opens the store once it can, and the Services reading it see the new store")
    func reopenAfterAFailure() async throws {
        let attempts = Attempts()
        let store: any ClientRecordRepository = InMemoryClientRecordRepository()
        let vault = VaultService(repository: nil) {
            attempts.count += 1
            return attempts.count >= 2 ? store : nil
        }
        let profile = ProfileService(vault: vault)

        #expect(!vault.reopen(), "still failing")
        #expect(vault.reopen())
        #expect(vault.isAvailable)
        try await store.save(ProfessionalProfile(
            displayName: "Maria Silva", businessName: "Glow", regionCode: "BR", timeZoneID: "America/Sao_Paulo",
            currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now
        ))
        await profile.load()
        #expect(profile.profile?.displayName == "Maria Silva")
    }

    @Test("An open store is never replaced, and a store handed in ready has nothing to reopen")
    func openStoreStays() {
        let attempts = Attempts()
        let vault = VaultService(repository: InMemoryClientRecordRepository()) {
            attempts.count += 1
            return InMemoryClientRecordRepository()
        }
        #expect(vault.reopen())
        #expect(attempts.count < 1, "the open store was not replaced")
        #expect(!VaultService(repository: nil).reopen())
    }
}
