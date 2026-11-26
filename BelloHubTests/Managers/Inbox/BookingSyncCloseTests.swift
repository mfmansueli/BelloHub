//
//  BookingSyncCloseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-04: her close of a link visit (Mark completed, a close in Visits to close, a no-show) and her undo of it
/// reach the server as `closeBookingByOwner`, through the outbound queue, and a sync keeps what she decided.
@MainActor
@Suite("BookingSyncService: closing a link visit")
struct BookingSyncCloseTests {
    private func start(with bookings: [IncomingBooking]) async -> InboxRig {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: bookings))
        await rig.start()
        return rig
    }

    private func sent(_ write: String, _ rig: InboxRig) async -> Bool {
        await Wait.until(timeout: .seconds(5)) { await rig.repository.writes.contains(write) }
    }

    /// Undo a minute after the visit last changed (the sync that read the server's answer may have stamped it).
    private func reopenRightAway(_ id: UUID, _ rig: InboxRig) async throws {
        let stored = try #require(await rig.visits(bookingID: "bk-1").first { $0.id == id })
        try await rig.appointments.reopen(id: id, now: stored.updatedAt.addingTimeInterval(60))
    }

    @Test("Mark completed reaches the server, which then reads completed, and a sync keeps it")
    func completedReachesServer() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.complete(id: visit.id, now: TestClock.now)
        let closed = await sent("closeBookingByOwner:bk-1:completed", rig)
        await rig.sync.syncAsync()

        #expect(closed)
        #expect(await rig.repository.bookings.first?.status == .completed)
        #expect(await rig.visits(bookingID: "bk-1").map(\.status) == [.completed])
    }

    @Test("A no-show counts by phone first, then closes the visit as not attended")
    func noShowMarksThenCloses() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.markNoShow(id: visit.id, forgive: false, now: TestClock.now)
        let closed = await sent("closeBookingByOwner:bk-1:noShow", rig)

        #expect(closed)
        let writes = await rig.repository.writes
        let mark = try #require(writes.firstIndex(of: "markNoShow:mark:+5511981234410:bk-1"))
        let close = try #require(writes.firstIndex(of: "closeBookingByOwner:bk-1:noShow"))
        #expect(mark < close)
        #expect(await rig.repository.bookings.first?.status == .noShow)
    }

    @Test("A no-show with no phone known still closes the visit on the server")
    func noShowWithoutPhoneStillCloses() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1, phone: "")])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.markNoShow(id: visit.id, forgive: false, now: TestClock.now)

        #expect(await sent("closeBookingByOwner:bk-1:noShow", rig))
        #expect(await !rig.repository.writes.contains { $0.hasPrefix("markNoShow") })
        #expect(await rig.repository.bookings.first?.status == .noShow)
    }

    @Test("Undoing Mark completed reopens the booking on the server, and a sync keeps the visit open")
    func reopenedReachesServer() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.complete(id: visit.id, now: TestClock.now)
        _ = await sent("closeBookingByOwner:bk-1:completed", rig)
        try await reopenRightAway(visit.id, rig)
        let reopened = await sent("closeBookingByOwner:bk-1:reopened", rig)
        await rig.sync.syncAsync()

        #expect(reopened)
        #expect(await rig.repository.bookings.first?.status == .confirmed)
        #expect(await rig.visits(bookingID: "bk-1").map(\.status).allSatisfy(\.holdsTime))
    }

    @Test("Undoing a no-show unmarks it and reopens the booking")
    func undoneNoShowReopens() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.markNoShow(id: visit.id, forgive: false, now: TestClock.now)
        _ = await sent("closeBookingByOwner:bk-1:noShow", rig)
        try await reopenRightAway(visit.id, rig)

        #expect(await sent("closeBookingByOwner:bk-1:reopened", rig))
        #expect(await rig.repository.writes.contains("markNoShow:unmark:+5511981234410:bk-1"))
        #expect(await rig.repository.bookings.first?.status == .confirmed)
    }

    @Test("While the server answers TRY_AGAIN the close waits in the queue and the visit stays closed")
    func closeWaitsWhileServerIsNotReady() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: -1)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)
        await rig.repository.setCloseFailure(.busy)

        try await rig.appointments.complete(id: visit.id, now: TestClock.now)
        let waiting = await Wait.untilMain(timeout: .seconds(5)) { rig.queue.waitingOn == .busy }
        await rig.sync.syncAsync()

        #expect(waiting)
        #expect(rig.queue.pending.contains { $0.kind == .closeBookingByOwner(BookingClose(bookingId: "bk-1",
                                                                                          outcome: .completed)) })
        #expect(await rig.visits(bookingID: "bk-1").map(\.status) == [.completed])

        await rig.repository.setCloseFailure(nil)
        await rig.queue.flushAsync()
        #expect(rig.queue.pending.isEmpty)
        #expect(await rig.repository.bookings.first?.status == .completed)
    }
}
