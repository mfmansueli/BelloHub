//
//  InboxSnapshotMovesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-19: the activity card says "from → to", so the snapshot remembers where a moved booking started.
@Suite("InboxSnapshot moves")
struct InboxSnapshotMovesTests {
    private func booking(_ start: Date, updated: Date, moves: Int = 0) -> IncomingBooking {
        var booking = makeIncomingBooking(id: "b1", status: .confirmed)
        booking.startsAt = start
        booking.endsAt = start.addingTimeInterval(3_600)
        booking.updatedAt = updated
        booking.rescheduleCount = moves
        return booking
    }

    @Test("A move remembers the start this iPhone knew; a second unseen move keeps the first one")
    func remembersTheFirstStart() {
        var snapshot = InboxSnapshot()
        snapshot.replaceBookings(with: [booking(TestClock.days(2), updated: TestClock.days(-3))])
        snapshot.replaceBookings(with: [booking(TestClock.days(4), updated: TestClock.days(-2), moves: 1)])
        #expect(snapshot.movedFrom["b1"] == TestClock.days(2))

        snapshot.replaceBookings(with: [booking(TestClock.days(5), updated: TestClock.days(-1), moves: 2)])
        #expect(snapshot.movedFrom["b1"] == TestClock.days(2), "she has not seen the first move yet")

        let activity = BookingActivity.make(
            changes: snapshot.unseenChanges, visitIDs: [:], movedFrom: snapshot.movedFrom, now: TestClock.now
        )
        #expect(activity.items.first?.movedFrom == TestClock.days(2))
    }

    @Test("Once seen, the next move starts from the new time; a booking gone from the read is forgotten")
    func seenAndGone() {
        var snapshot = InboxSnapshot()
        snapshot.replaceBookings(with: [booking(TestClock.days(2), updated: TestClock.days(-3))])
        snapshot.replaceBookings(with: [booking(TestClock.days(4), updated: TestClock.days(-2), moves: 1)])
        snapshot.seenUpdates["b1"] = TestClock.days(-2)
        snapshot.replaceBookings(with: [booking(TestClock.days(6), updated: TestClock.days(-1), moves: 2)])
        #expect(snapshot.movedFrom["b1"] == TestClock.days(4))

        snapshot.replaceBookings(with: [])
        #expect(snapshot.movedFrom.isEmpty)
    }
}
