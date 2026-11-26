//
//  ClientRegistrationNudgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// FT-12: Home's free-registration card is put away through the registration service, which keeps the dismissals in
/// the session's store, so every Home built in a session (and a UI-test launch's emptied suite) reads the same ones.
@MainActor
@Suite("ClientRegistrationService: Home's card")
struct ClientRegistrationNudgeTests {
    @Test("Home's card dismissals are the store's: saved when she puts it away, read again with the count (FT-12)")
    func nudgeDismissalsFollowTheStore() async throws {
        let store = FakeRegistrationNudgeStore(stored: [RegistrationNudge.Dismissal(remaining: 3, at: TestClock.now)])
        let service = ClientRegistrationService(
            vault: VaultService(repository: InMemoryClientRecordRepository()), nudges: store
        )
        #expect(service.nudgeDismissals == [RegistrationNudge.Dismissal(remaining: 3, at: TestClock.now)])

        service.dismissNudge(.fewLeft(remaining: 2), now: TestClock.now)
        #expect(store.stored.map(\.remaining) == [3, 2])

        // A deleted account empties the defaults while the service lives on: the next read starts clean.
        store.save([])
        await service.refreshUsage()
        #expect(service.nudgeDismissals.isEmpty)
    }
}
