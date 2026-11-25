//
//  ClientDeletionNoticeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientDeletionNotice")
struct ClientDeletionNoticeTests {
    @Test("Only the appointments that still hold a time from now on are named, soonest first (CLI-12)")
    func upcomingOnly() {
        let client = UUID()
        let later = makeAppointment(clientID: client, daysFromNow: 9, status: .confirmed)
        let sooner = makeAppointment(clientID: client, daysFromNow: 2, status: .booked)
        let past = makeAppointment(clientID: client, daysFromNow: -3, status: .completed)
        let canceled = makeAppointment(clientID: client, daysFromNow: 4, status: .cancelled)

        let upcoming = ClientDeletionNotice.upcoming([later, past, canceled, sooner], now: TestClock.now)

        #expect(upcoming.map(\.id) == [sooner.id, later.id])
    }

    @Test("No appointments to come is an empty list: the confirmation says only what is deleted")
    func nothingToCome() {
        let client = UUID()
        let past = makeAppointment(clientID: client, daysFromNow: -1, status: .noShow)
        #expect(ClientDeletionNotice.upcoming([past], now: TestClock.now).isEmpty)
    }
}
