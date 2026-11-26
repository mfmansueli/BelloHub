//
//  PushEventTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the app reads from a push payload (API.md section 7): kind, id and, since D67, whether the server showed an
/// alert for a mailbox item.
@Suite("PushEvent")
struct PushEventTests {
    @Test("A mailbox push that showed the server's alert says so; a wake-up only does not")
    func alerted() throws {
        let alerted = try #require(
            PushEvent(userInfo: ["kind": "mailbox", "id": "ck-1", "alerted": "1"], wasOpened: false)
        )
        #expect(alerted.kind == .mailbox)
        #expect(alerted.id == "ck-1")
        #expect(alerted.alerted)

        let silent = try #require(PushEvent(userInfo: ["kind": "mailbox", "id": "ck-1"], wasOpened: false))
        #expect(!silent.alerted)
    }

    @Test("A booking push says what happened; a move or a cancel names the booking whose alert is out of date")
    func bookingEvent() throws {
        let moved = try #require(
            PushEvent(userInfo: ["kind": "booking", "id": "bk-1", "event": "moved"], wasOpened: false)
        )
        #expect(moved.bookingEvent == .moved && moved.outdatedVisitAlertBookingID == "bk-1")
        let cancelled = PushEvent(userInfo: ["kind": "booking", "id": "bk-1", "event": "cancelled"], wasOpened: false)
        #expect(cancelled?.outdatedVisitAlertBookingID == "bk-1")
        let new = PushEvent(userInfo: ["kind": "booking", "id": "bk-1", "event": "new"], wasOpened: false)
        #expect(new?.bookingEvent == .new && new?.outdatedVisitAlertBookingID == nil)
        let old = PushEvent(userInfo: ["kind": "booking", "id": "bk-1"], wasOpened: false)
        #expect(old?.bookingEvent == nil && old?.outdatedVisitAlertBookingID == nil, "an older server sends no event")
        let late = PushEvent(userInfo: ["kind": "bookingLate", "id": "bk-1", "event": "moved"], wasOpened: false)
        #expect(late?.bookingEvent == nil)
    }

    @Test("A payload that is not ours is no event")
    func notOurs() {
        #expect(PushEvent(userInfo: ["aps": ["alert": "hi"]], wasOpened: false) == nil)
        #expect(PushEvent(userInfo: ["kind": "unknown"], wasOpened: false) == nil)
    }
}
