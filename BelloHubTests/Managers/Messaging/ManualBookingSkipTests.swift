//
//  ManualBookingSkipTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D-E: a visit added by hand while her page is not online, or for a client with no phone, stays on the iPhone with
/// no warning and no retry; visits already stuck with a warning are cleaned up (CALENDAR-APPOINTMENTS-03,
/// CROSS-SYSTEM-03).
@Suite("Manual booking: skipped silently")
@MainActor
struct ManualBookingSkipTests {
    private func makeModel(
        _ world: CalendarWorld, clientID: UUID, clientLinks: ClientLinkService
    ) -> NewAppointmentViewModel {
        NewAppointmentViewModel(
            clientID: clientID, startsAt: friday("10:00"), timeZoneID: "America/Sao_Paulo",
            appointments: world.appointments, timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup,
            vault: world.vault, profileService: world.profile, clientLinks: clientLinks, now: { TestClock.now }
        )
    }

    private func makeServices(
        _ world: CalendarWorld, inbox: FakeInboxRepository, defaults: UserDefaults
    ) -> InboxServices {
        InboxServices.make(
            repository: inbox, keys: KeyManager(store: InMemoryKeyStore(seed: VaultVectors.entropy)),
            vault: world.vault, appointments: world.appointments, pushProvider: FakePushTokenProvider(),
            defaults: defaults, retryDelays: [.seconds(600)], pollInterval: nil
        )
    }

    @Test("While the page is not online the visit is not sent and carries no warning")
    func pageNotOnline() async throws {
        let world = try await CalendarWorld.make()
        let inbox = FakeInboxRepository()
        await inbox.setWriteFailure(.rejected)
        let links = ClientLinkService(repository: inbox)
        links.isBookingPageLive = { false }
        let model = makeModel(world, clientID: world.ana.id, clientLinks: links)
        await model.loadAsync()

        #expect(await model.bookAsync())

        let visit = try #require(try await world.appointments.appointments(for: world.ana.id).first)
        #expect(visit.manualBookingSyncIssue == nil && visit.bookingID == nil)
        #expect(await inbox.writes.isEmpty)
        #expect(model.saveErrorMessage == nil)
    }

    @Test("A client with no phone is not sent and carries no warning")
    func clientWithoutPhone() async throws {
        let world = try await CalendarWorld.make()
        let inbox = FakeInboxRepository()
        await inbox.setWriteFailure(.rejected)
        let model = makeModel(world, clientID: world.beatriz.id, clientLinks: ClientLinkService(repository: inbox))
        await model.loadAsync()

        #expect(await model.bookAsync())

        let visit = try #require(try await world.appointments.appointments(for: world.beatriz.id).first)
        #expect(visit.manualBookingSyncIssue == nil)
        #expect(await inbox.writes.isEmpty)
    }

    @Test("Visits stuck with a booking-site warning are cleaned up when they no longer go to the site")
    func stuckWarningsCleared() async throws {
        let world = try await CalendarWorld.make()
        let suite = "test.manual.skip.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let services = makeServices(world, inbox: FakeInboxRepository(), defaults: defaults)
        var noPhone = makeVisit(clientID: world.beatriz.id, start: friday("10:00"))
        noPhone.manualBookingSyncIssue = .failed
        var withPhone = makeVisit(clientID: world.ana.id, start: friday("14:00"))
        withPhone.manualBookingSyncIssue = .failed
        try await world.appointments.book(noPhone)
        try await world.appointments.book(withPhone)

        await services.clearSkippedManualBookings(now: TestClock.now)
        #expect(try await world.appointments.appointment(id: noPhone.id)?.manualBookingSyncIssue == nil)
        #expect(try await world.appointments.appointment(id: withPhone.id)?.manualBookingSyncIssue == .failed)

        services.clientLinks.isBookingPageLive = { false }
        await services.clearSkippedManualBookings(now: TestClock.now)
        #expect(try await world.appointments.appointment(id: withPhone.id)?.manualBookingSyncIssue == nil)
    }

    @Test("A queued registration for a visit that no longer goes to the site is dropped without a call")
    func queuedRetryDropped() async throws {
        let world = try await CalendarWorld.make()
        let suite = "test.manual.skip.retry.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let inbox = FakeInboxRepository()
        let services = makeServices(world, inbox: inbox, defaults: defaults)
        var visit = makeVisit(clientID: world.beatriz.id, start: friday("10:00"))
        visit.manualBookingSyncIssue = .failed
        try await world.appointments.book(visit)
        services.bookings.startListening(userId: "skip-test")
        defer { services.bookings.stopListening() }

        services.clientLinks.retryManualBooking(id: visit.id, timeZoneID: "America/Sao_Paulo", locale: "pt-BR")

        #expect(await Wait.untilMain { services.queue.pending.isEmpty && !services.queue.isFlushing })
        #expect(await !inbox.writes.contains { $0.hasPrefix("registerManualBooking") })
        #expect(try await world.appointments.appointment(id: visit.id)?.manualBookingSyncIssue == nil)
    }
}
