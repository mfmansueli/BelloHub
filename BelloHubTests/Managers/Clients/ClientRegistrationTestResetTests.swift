//
//  ClientRegistrationTestResetTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Test builds only: Plan's reset puts the free registrations back to 0 of 10 (the owner tests the limit again on her
/// own iPhone). Both halves of the count on the iPhone (D59) go back to zero, on both vault implementations, and her
/// clients stay.
@MainActor
@Suite("ClientRegistrationService: test-build reset", .serialized)
struct ClientRegistrationTestResetTests {
    private func person(_ index: Int) -> Client {
        Client(name: "Person \(index)", phoneE164: String(format: "+55119%08d", index), source: .manual,
               createdAt: TestClock.now)
    }

    @Test("All ten free registrations come back and her clients stay", arguments: RepositoryFlavor.allCases)
    func resetPutsTheFreeRegistrationsBack(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make()
        let allowance = FakeRegistrationAllowanceStore(count: nil)
        let service = ClientRegistrationService(
            vault: VaultService(repository: repository), subscription: FakeSubscriptionStatus(hasActivePlan: false),
            allowance: allowance
        )
        for index in 1...10 { _ = try await service.register(person(index)) }
        #expect(try await service.register(person(11)) == .needsSubscription)

        try await service.resetFreeRegistrationsForTesting()

        #expect(service.usage.used == 0)
        #expect(service.usage.remainingFree == 10)
        #expect(allowance.count == .zero, "the Keychain count goes down too")
        #expect(try await repository.registrationLedger().isEmpty)
        #expect(try await repository.allClients().count == 10, "her clients stay")
        #expect(try await service.register(person(11)) == .registered)
        #expect(service.usage.used == 1)
    }
}
