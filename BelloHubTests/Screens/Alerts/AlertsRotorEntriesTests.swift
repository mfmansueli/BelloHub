//
//  AlertsRotorEntriesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AlertsRotorEntries")
struct AlertsRotorEntriesTests {
    private let english = Locale(identifier: "en_US")

    @Test("Needs your answer lists the cards that wait for her, in the screen's order, by their card ids")
    func decisionsInOrder() {
        let moved = BookingAttentionAlerts.RefusedMove(
            id: UUID(), clientName: "Carla Dias", attemptedStart: TestClock.now, reason: .timeTaken
        )
        let inbox = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b1", clientName: "Ana Costa")],
            reschedules: [makeRescheduleRequest(id: "r1")], waitingCount: 3, hasOpenTime: false
        )
        let mailbox = MailboxAlerts(items: [
            .unopened(id: "m0"),
            .dataRequest(id: "m1", isDeletion: true, name: "Bia", phone: "+5511900000000", note: nil, who: nil),
            .unmatched(id: "m2", isForm: true)
        ], imported: [])
        let entries = AlertsRotorEntries.needsAnswer(AlertsRotorEntries.Input(
            attention: BookingAttentionAlerts(refusedMoves: [moved]), inbox: inbox, mailbox: mailbox
        ), locale: english)
        #expect(entries.map(\.id) == [
            "alerts.moveRefused.\(moved.id.uuidString)", "alerts.request.b1", "alerts.reschedule.r1",
            "alerts.mailbox.m1", "alerts.mailbox.m2"
        ])
        #expect(entries[1].label.hasPrefix("Booking request") && entries[1].label.hasSuffix("Ana Costa"))
        #expect(entries[3].label.hasSuffix("Bia"))
    }

    @Test("The waitlist, a mailbox item that did not open and news she only reads are not in it")
    func onlyDecisions() {
        let inbox = InboxAlerts(bookingRequests: [], reschedules: [], waitingCount: 4, hasOpenTime: true)
        let mailbox = MailboxAlerts(items: [.unopened(id: "m0")], imported: [])
        let input = AlertsRotorEntries.Input(inbox: inbox, mailbox: mailbox)
        #expect(AlertsRotorEntries.needsAnswer(input, locale: english).isEmpty)
        #expect(AlertsRotorEntries.needsAnswer(AlertsRotorEntries.Input(), locale: english).isEmpty)
    }

    @Test("A stop never reads the isolate marks around a name")
    func cleanLabels() {
        let inbox = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b1", clientName: "\u{2068}Ana\u{2069}")], reschedules: [],
            waitingCount: 0, hasOpenTime: false
        )
        let label = AlertsRotorEntries.needsAnswer(AlertsRotorEntries.Input(inbox: inbox), locale: english)[0].label
        #expect(!label.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) })
    }
}
