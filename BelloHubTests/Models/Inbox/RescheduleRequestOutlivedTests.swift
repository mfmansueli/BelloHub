//
//  RescheduleRequestOutlivedTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RescheduleRequest outlived (JOURNEY-16)")
struct RescheduleRequestOutlivedTests {
    private func makePair(
        status: IncomingBookingStatus = .confirmed, movedBy minutes: Double = 0
    ) -> (RescheduleRequest, IncomingBooking) {
        var booking = makeIncomingBooking(id: "bk-1", status: status, daysAhead: 1)
        let request = makeRescheduleRequest(bookingID: "bk-1", currentStart: booking.startsAt)
        booking.startsAt = booking.startsAt.addingTimeInterval(minutes * 60)
        return (request, booking)
    }

    @Test("A request about the visit as it is stays open")
    func open() {
        let (request, booking) = makePair()
        #expect(!request.isOutlived(by: booking))
        #expect(!request.isOutlived(by: nil), "a booking outside the synced window changes nothing")
    }

    @Test("A canceled or moved visit ends the request")
    func outlived() {
        let (cancelled, cancelledBooking) = makePair(status: .cancelledByClient)
        #expect(cancelled.isOutlived(by: cancelledBooking))
        let (moved, movedBooking) = makePair(movedBy: 30)
        #expect(moved.isOutlived(by: movedBooking))
    }

    @Test("Alerts and the badge list only requests about the visit as it is")
    func snapshotList() {
        let (request, booking) = makePair()
        var snapshot = InboxSnapshot(bookings: [booking], rescheduleRequests: [request])
        #expect(snapshot.pendingReschedules.map(\.id) == [request.id])
        snapshot.bookings[0].status = .cancelledByPro
        #expect(snapshot.pendingReschedules.isEmpty)
        #expect(AlertsBadge.count(snapshot: snapshot, refusedMoves: 0, conflicts: 0, now: TestClock.now) == 0)
    }
}
