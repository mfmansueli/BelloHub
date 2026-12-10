//
//  ClientRegistrationImportWorkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// An import never goes quadratic: it reads the client list and the ledger a fixed number of times, whatever its size,
/// and saves each new row once. Counted rather than timed, since on a busy Mac the time of an import is mostly the
/// wait for the main actor after each save (the 60 s limit that used to stand here failed on load, not on code).
@MainActor
@Suite("ClientRegistrationService: import work")
struct ClientRegistrationImportWorkTests {
    /// Imports `rows` new clients with a plan into a fresh in-memory vault and returns what the vault was asked to do.
    private func importWork(rows: Int) async throws -> VaultCallCounts {
        let repository = InMemoryClientRecordRepository(clock: { TestClock.now })
        let service = ClientRegistrationService(
            vault: VaultService(repository: repository), subscription: FakeSubscriptionStatus(hasActivePlan: true)
        )
        let batch = (1...rows).map {
            Client(name: "Person \($0)", phoneE164: String(format: "+55119%08d", $0), source: .manual,
                   createdAt: TestClock.now)
        }

        let result = try await service.importClients(batch)

        #expect(result.registered == rows)
        return await repository.calls
    }

    @Test("Reads the list and the ledger as often for 2,000 rows as for 200, and saves each row once")
    func readsStayFixedAndSavesGrowWithTheRows() async throws {
        let small = try await importWork(rows: 200)
        let large = try await importWork(rows: 2_000)

        #expect(small.clientSaves == 200)
        #expect(large.clientSaves == 2_000)
        #expect(large.clientListReads == small.clientListReads, "the whole list is read again per row")
        #expect(large.ledgerReads == small.ledgerReads, "the ledger is read again per row")
        #expect(large.clientListReads <= 2 && large.ledgerReads <= 2, "\(large)")
    }
}
