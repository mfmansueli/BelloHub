//
//  BookingSyncRefusedMoveTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A move the server refuses is never a silent revert: the visit goes back to the server's time and keeps the refusal
/// until she chooses another time or keeps this one (CALENDAR-APPOINTMENTS-07, CROSS-SYSTEM-04).
@MainActor
@Suite("BookingSyncService: refused moves")
struct BookingSyncRefusedMoveTests {
    private struct Refused {
        let rig: InboxRig
        let visit: Appointment
        let attempted: Date
    }

    /// Starts with one confirmed link visit and moves it while the server is away, then lets the server refuse it.
    private func refusedMove(with failure: BookingRepositoryError) async throws -> Refused {
        let rig = InboxRig(repository: FakeInboxRepository(
            bookings: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)]
        ))
        await rig.start()
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)
        let attempted = visit.startsAt.addingTimeInterval(3 * 3600)
        await rig.repository.setWriteFailure(.unreachable)
        try await rig.appointments.reschedule(id: visit.id, to: attempted, now: TestClock.now)
        #expect(await rig.waitsOffline(), "the move waits in the queue")
        await rig.repository.setWriteFailure(failure)
        await rig.sendQueued()
        await rig.repository.setWriteFailure(nil)
        return Refused(rig: rig, visit: visit, attempted: attempted)
    }

    /// Waits until the sync the refusal started has put the visit back at the server's time and ended. Her next step
    /// (keep the time, move again) then never runs beside that import, which read the visit before her change and
    /// would write the refusal back over it.
    private func settled(_ refused: Refused) async -> Bool {
        let (rig, visit) = (refused.rig, refused.visit)
        let back = await Wait.until {
            let current = await rig.visits(bookingID: "bk-1").first
            return current?.startsAt == visit.startsAt && current?.moveRefusal != nil
        }
        let ended = await Wait.untilMain { !rig.sync.isSyncing && rig.sync.refusedMoves.map(\.id) == [visit.id] }
        return back && ended
    }

    @Test("A move refused because the time was taken online goes back to the server's time and says so")
    func timeTaken() async throws {
        let refused = try await refusedMove(with: .conflict)
        let rig = refused.rig
        let visit = refused.visit
        let attempted = refused.attempted
        defer { rig.cleanUp() }

        let settled = await Wait.until {
            let current = await rig.visits(bookingID: "bk-1").first
            return current?.startsAt == visit.startsAt && current?.moveRefusal?.reason == .timeTaken
        }
        #expect(settled)
        #expect(await rig.visits(bookingID: "bk-1").first?.moveRefusal?.attemptedStart == attempted)
        #expect(await Wait.untilMain { rig.sync.refusedMoves.map(\.id) == [visit.id] })
        #expect(rig.queue.pending.isEmpty, "a refusal is final: nothing is retried")
    }

    @Test("Keeping the current time clears the refusal from the visit and from Alerts")
    func keepCurrentTime() async throws {
        let refused = try await refusedMove(with: .conflict)
        let (rig, visit) = (refused.rig, refused.visit)
        defer { rig.cleanUp() }
        #expect(await settled(refused))

        await rig.sync.keepCurrentTime(appointmentID: visit.id)

        #expect(rig.sync.refusedMoves.isEmpty)
        #expect(await rig.visits(bookingID: "bk-1").first?.moveRefusal == nil)
    }

    @Test("Moving the visit again replaces the refusal")
    func movingAgain() async throws {
        let refused = try await refusedMove(with: .rejected)
        let (rig, visit) = (refused.rig, refused.visit)
        defer { rig.cleanUp() }
        #expect(await settled(refused))
        #expect(await rig.visits(bookingID: "bk-1").first?.moveRefusal?.reason == .refused)

        let moved = try await rig.appointments.reschedule(
            id: visit.id, to: visit.startsAt.addingTimeInterval(86_400), now: TestClock.now
        )

        #expect(moved.moveRefusal == nil)
    }

    @Test("What she is told depends on why the server refused; no server, no refusal")
    func reasons() {
        #expect(BookingSyncService.refusalReason(for: .conflict) == .timeTaken)
        #expect(BookingSyncService.refusalReason(for: .rejected) == .refused)
        #expect(BookingSyncService.refusalReason(for: .notPublishedYet) == nil)
    }

    @Test("Alerts lists refused moves that still hold time, soonest first, with the client's name")
    func attentionAlerts() {
        let ana = UUID()
        let refusal = LinkMoveRefusal(attemptedStart: friday("15:00"), reason: .timeTaken, refusedAt: TestClock.now)
        var later = makeVisit(clientID: ana, start: friday("16:00"))
        later.moveRefusal = refusal
        var sooner = makeVisit(clientID: ana, start: friday("09:00"))
        sooner.moveRefusal = refusal
        var cancelled = makeVisit(clientID: ana, start: friday("11:00"), status: .cancelled)
        cancelled.moveRefusal = refusal

        let alerts = BookingAttentionAlerts.make(refusedMoves: [later, cancelled, sooner], clientNames: [ana: "Ana"])

        #expect(alerts.refusedMoves.map(\.id) == [sooner.id, later.id])
        #expect(alerts.refusedMoves.first?.clientName == "Ana")
        #expect(alerts.refusedMoves.first?.attemptedStart == friday("15:00"))
        #expect(BookingAttentionAlerts.make(refusedMoves: [], clientNames: [:]).isEmpty)
    }
}
