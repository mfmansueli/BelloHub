//
//  BookingSyncUndoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her undo of a no-show or of her cancel, and a new service in Edit visit, reach the server for a link visit and a
/// sync keeps them (WORK-06, WORK-07).
@MainActor
@Suite("BookingSyncService: undo and edit")
struct BookingSyncUndoTests {
    private func start(with bookings: [IncomingBooking]) async -> InboxRig {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: bookings))
        await rig.start()
        return rig
    }

    /// Undo a minute after the visit last changed (the sync that read the server's answer may have stamped it).
    private func reopenRightAway(_ id: UUID, _ rig: InboxRig) async throws {
        let stored = try #require(await rig.visits(bookingID: "bk-1").first { $0.id == id })
        try await rig.appointments.reopen(id: id, now: stored.updatedAt.addingTimeInterval(60))
    }

    @Test("Undoing a no-show unmarks it on the server, which confirms the booking again")
    func undoneNoShowReachesServer() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.markNoShow(id: visit.id, forgive: false, now: TestClock.now)
        _ = await Wait.until(timeout: .seconds(5)) { await rig.repository.bookings.first?.status == .noShow }
        try await reopenRightAway(visit.id, rig)
        let sent = await Wait.until(timeout: .seconds(5)) {
            await rig.repository.writes.contains("markNoShow:unmark:+5511981234410:bk-1")
        }
        await rig.sync.syncAsync()

        #expect(sent)
        #expect(await rig.repository.bookings.first?.status == .confirmed)
        #expect(await rig.visits(bookingID: "bk-1").map(\.status).allSatisfy(\.holdsTime))
    }

    @Test("Undoing her cancel restores the booking on the server, and a sync keeps the visit open")
    func undoneCancelReachesServer() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.cancel(id: visit.id, by: .professional, policy: .standard, now: TestClock.now)
        _ = await Wait.until(timeout: .seconds(5)) { await rig.repository.bookings.first?.status == .cancelledByPro }
        try await reopenRightAway(visit.id, rig)
        let sent = await Wait.until(timeout: .seconds(5)) {
            await rig.repository.writes.contains("restoreBookingByOwner:bk-1")
        }
        await rig.sync.syncAsync()

        #expect(sent)
        #expect(await rig.repository.bookings.first?.status == .confirmed)
        #expect(await rig.visits(bookingID: "bk-1").map(\.status).allSatisfy(\.holdsTime))
    }

    @Test("A new service on a link visit reaches the server with the new end")
    func newServiceReachesServer() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)
        let service = Service(name: "Deep Cleansing", durationMinutes: 90)

        try await rig.appointments.edit(id: visit.id, now: TestClock.now) {
            AppointmentEditRules.edited($0, service: service, note: "")
        }
        let sent = await Wait.until(timeout: .seconds(5)) {
            await rig.repository.writes.contains("updateBookingByOwner:bk-1:Deep Cleansing")
        }
        await rig.sync.syncAsync()

        #expect(sent)
        let stored = try #require(await rig.visits(bookingID: "bk-1").first)
        #expect(stored.serviceName == "Deep Cleansing")
        #expect(stored.endsAt == visit.startsAt.addingTimeInterval(90 * 60))
    }
}
