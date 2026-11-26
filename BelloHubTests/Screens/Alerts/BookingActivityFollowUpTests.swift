//
//  BookingActivityFollowUpTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BookingActivity follow-up (HOME-07)")
struct BookingActivityFollowUpTests {
    private let visitID = UUID()

    private func makeItem(_ kind: BookingActivity.Kind, visit: Bool = true) -> BookingActivity.Item {
        BookingActivity.Item(
            id: "bk-1", kind: kind, clientName: "Ana", startsAt: TestClock.now, visitID: visit ? visitID : nil
        )
    }

    @Test("Running late has Reply about the visit")
    func late() {
        #expect(BookingActivity.followUp(for: makeItem(.late), hasWaitlist: true) == .reply(visitID: visitID))
        #expect(BookingActivity.followUp(for: makeItem(.late, visit: false), hasWaitlist: false) == nil)
    }

    @Test("A cancellation offers the time when somebody waits, a message otherwise")
    func cancelled() {
        #expect(BookingActivity.followUp(for: makeItem(.cancelled), hasWaitlist: true) == .offerTime)
        #expect(BookingActivity.followUp(for: makeItem(.cancelled), hasWaitlist: false) == .message(visitID: visitID))
    }

    @Test("New bookings, moves and confirmations only need to be seen")
    func seenOnly() {
        for kind in [BookingActivity.Kind.booked, .moved, .confirmed] {
            #expect(BookingActivity.followUp(for: makeItem(kind), hasWaitlist: true) == nil)
        }
    }
}
