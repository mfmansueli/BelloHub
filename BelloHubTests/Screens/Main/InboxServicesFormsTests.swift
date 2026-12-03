//
//  InboxServicesFormsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the app does when it opens unlocked or comes back (`RootView`): her links and the waiting answers are read
/// again, so a change made meanwhile (another iPhone, a widget, the mailbox) shows.
@MainActor
@Suite("InboxServices, her forms")
struct InboxServicesFormsTests {
    @Test("Reading her forms again shows the links and answers kept since the last time")
    func readAgain() async throws {
        let world = try await CalendarWorld.make()
        let suite = "InboxServicesFormsTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let services = InboxServices.make(
            repository: FakeInboxRepository(), keys: KeyManager(store: InMemoryKeyStore(seed: VaultVectors.entropy)),
            vault: world.vault, appointments: world.appointments, pushProvider: FakePushTokenProvider(),
            defaults: defaults, retryDelays: [.seconds(600)], pollInterval: nil
        )
        await services.loadForms()
        #expect(services.formLinks.links.isEmpty && services.formResponses.newResponses.isEmpty)
        let repository = try #require(world.vault.repository)
        let link = makeFormLink(clientID: world.ana.id)
        try await repository.save(link)
        _ = try await repository.importFormResponse(makeFormResponse(clientID: world.ana.id))

        await services.loadForms()

        #expect(services.formLinks.links.map(\.id) == [link.id])
        #expect(services.formResponses.newResponses.map(\.clientID) == [world.ana.id])
    }
}
