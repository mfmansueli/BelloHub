//
//  BookingActivityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BookingActivity")
struct BookingActivityTests {
    private func makeChange(
        _ id: String, status: IncomingBookingStatus = .confirmed, hoursAgo: Double = 1,
        configure: (inout IncomingBooking) -> Void = { _ in }
    ) -> IncomingBooking {
        var booking = makeIncomingBooking(id: id, status: status)
        booking.updatedAt = TestClock.now.addingTimeInterval(-hoursAgo * 3_600)
        configure(&booking)
        return booking
    }

    @Test("Each change says what the client did")
    func kinds() {
        #expect(BookingActivity.kind(of: makeChange("a")) == .booked)
        #expect(BookingActivity.kind(of: makeChange("b", status: .cancelledByClient)) == .cancelled)
        #expect(BookingActivity.kind(of: makeChange("c") { $0.rescheduleCount = 1 }) == .moved)
        #expect(BookingActivity.kind(of: makeChange("d") { $0.clientConfirmedAt = TestClock.now }) == .confirmed)
        #expect(BookingActivity.kind(of: makeChange("e") { $0.lateByMinutes = 10 }) == .late)
    }

    @Test("A move then a confirmation reads confirmed; a confirmation then a move reads moved (JOURNEY-19)")
    func lastChangeWins() {
        let confirmedAfter = makeChange("a") {
            $0.rescheduleCount = 1
            $0.clientConfirmedAt = $0.updatedAt.addingTimeInterval(-1)
        }
        let movedAfter = makeChange("b") {
            $0.rescheduleCount = 1
            $0.clientConfirmedAt = $0.updatedAt.addingTimeInterval(-3_600)
        }
        #expect(BookingActivity.kind(of: confirmedAfter) == .confirmed)
        #expect(BookingActivity.kind(of: movedAfter) == .moved)
    }

    @Test("A booking at her no-show limit says so and offers her client's no-show history (JOURNEY-07)")
    func atNoShowLimit() throws {
        let clientID = UUID()
        let booking = makeChange("a") { $0.noShowLimitReached = true }
        let activity = BookingActivity.make(
            changes: [booking], visitIDs: [:], clientIDs: [booking.client.phone: clientID], now: TestClock.now
        )
        let item = try #require(activity.items.first)
        #expect(item.atNoShowLimit && item.clientID == clientID)
        #expect(BookingActivity.followUp(for: item, hasWaitlist: true) == .noShowLimit(clientID: clientID))
        let plain = try #require(BookingActivity.make(changes: [makeChange("b")], visitIDs: [:], now: TestClock.now)
            .items.first)
        #expect(!plain.atNoShowLimit && BookingActivity.followUp(for: plain, hasWaitlist: false) == nil)
    }

    @Test("Her own cancel, a visit she added and a finished visit are not news from a client")
    func notHers() {
        #expect(BookingActivity.kind(of: makeChange("a", status: .cancelledByPro)) == nil)
        #expect(BookingActivity.kind(of: makeChange("b", status: .completed)) == nil)
        #expect(BookingActivity.kind(of: makeChange("c") { $0.origin = "manual" }) == nil)
        #expect(BookingActivity.kind(of: makeChange("d", status: .pendingApproval)) == nil, "requests have a section")
    }

    @Test("Changes older than a week drop out; past the limit the rest is counted; the visit is linked")
    func windowAndLimit() {
        let changes = (0 ..< 10).map { makeChange("bk-\($0)", hoursAgo: Double($0)) }
            + [makeChange("old", hoursAgo: 200)]
        let visit = UUID()
        let activity = BookingActivity.make(changes: changes, visitIDs: ["bk-0": visit], now: TestClock.now)
        #expect(activity.items.count == BookingActivity.limit)
        #expect(activity.moreCount == 2)
        #expect(activity.count == 10)
        #expect(activity.items.first?.visitID == visit)
        #expect(!activity.items.contains { $0.id == "old" })
    }

    @Test("A change she has seen leaves the list")
    func seen() {
        let change = makeChange("bk-1")
        var snapshot = InboxSnapshot(bookings: [change])
        #expect(BookingActivity.make(changes: snapshot.unseenChanges, visitIDs: [:], now: TestClock.now).count == 1)
        snapshot.seenUpdates["bk-1"] = change.updatedAt
        #expect(BookingActivity.make(changes: snapshot.unseenChanges, visitIDs: [:], now: TestClock.now).isEmpty)
    }

    @Test("The Alerts badge counts requests, reschedules, refused moves, overlaps and new activity")
    func badge() {
        let snapshot = InboxSnapshot(
            bookings: [makeIncomingBooking(id: "req"), makeChange("bk-1"), makeChange("bk-2", status: .completed)],
            rescheduleRequests: [makeRescheduleRequest(id: "rr-1", currentStart: makeChange("bk-1").startsAt)]
        )
        #expect(AlertsBadge.count(snapshot: snapshot, refusedMoves: 1, conflicts: 2, now: TestClock.now) == 6)
        #expect(AlertsBadge.count(snapshot: InboxSnapshot(), refusedMoves: 0, conflicts: 0, now: TestClock.now) == 0)
    }

    @Test("Her clients' messages count too: check-ins and requests to handle, items to open or match (HOME-03)")
    func badgeCountsTheMailbox() {
        let checkin = MailboxMessage(
            id: "ck-1", bookingId: "bk-1", content: .checkin(feeling: "good", note: nil, photo: nil),
            receivedAt: TestClock.now, submittedAt: nil
        )
        let request = MailboxMessage(
            id: "dr-1", bookingId: "bk-1",
            content: .dataRequest(request: "copy", name: "Ana", phone: "+5511981234410", note: nil),
            receivedAt: TestClock.now, submittedAt: nil
        )
        let unmatchedForm = UndecryptableItem(id: "in-1", kind: .intake, reason: .unmatched, at: TestClock.now)
        let waiting = AlertsBadge.mailboxItems(messages: [checkin, request], undecryptable: [unmatchedForm])

        #expect(waiting == 3)
        #expect(AlertsBadge.count(
            snapshot: InboxSnapshot(), refusedMoves: 0, conflicts: 0, mailboxItems: waiting, now: TestClock.now
        ) == 3)
    }

    @Test("An overlap names the client and opens the visit she added; one without its booking is left out")
    func overlaps() {
        let snapshot = InboxSnapshot(bookings: [makeChange("bk-1")])
        let visit = UUID()
        let alerts = BookingAttentionAlerts.empty.adding(
            conflicts: [BookingConflict(bookingID: "bk-1", appointmentID: visit),
                        BookingConflict(bookingID: "gone", appointmentID: UUID())],
            snapshot: snapshot
        )
        #expect(alerts.overlaps.map(\.appointmentID) == [visit])
        #expect(alerts.overlaps.first?.clientName == "Ana Costa")
        #expect(alerts.count == 1 && !alerts.isEmpty)
    }
}
