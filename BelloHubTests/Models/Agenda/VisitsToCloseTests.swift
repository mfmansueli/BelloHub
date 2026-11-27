//
//  VisitsToCloseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitsToClose")
struct VisitsToCloseTests {
    private let ana = makeClient(name: "Ana Costa")

    private func make(_ visits: [Appointment], clients: [Client]? = nil) -> [Appointment] {
        VisitsToClose.make(
            appointments: visits, clients: clients ?? [ana], now: TestClock.now, calendar: TestClock.calendar()
        )
    }

    @Test("A past visit still booked or confirmed is to close, newest first")
    func pastOpenVisits() {
        let yesterday = makeAppointment(clientID: ana.id, daysFromNow: -1, status: .booked)
        let lastWeek = makeAppointment(clientID: ana.id, daysFromNow: -7, status: .confirmed)
        #expect(make([lastWeek, yesterday]).map(\.id) == [yesterday.id, lastWeek.id])
    }

    @Test("Closed visits, visits still running or ahead and very old ones are not listed")
    func onlyOpenAndOver() {
        let closed = [AppointmentStatus.completed, .noShow, .cancelled].map {
            makeAppointment(clientID: ana.id, daysFromNow: -1, status: $0)
        }
        let running = makeAppointment(clientID: ana.id, daysFromNow: 0, hour: 11, minutes: 120, status: .booked)
        let ahead = makeAppointment(clientID: ana.id, daysFromNow: 1, status: .booked)
        let old = makeAppointment(
            clientID: ana.id, daysFromNow: -(VisitsToClose.lookbackDays + 1), status: .booked
        )
        #expect(make(closed + [running, ahead, old]).isEmpty)
    }

    @Test("A visit of an archived client is not listed")
    func archivedClient() {
        let gone = makeClient(name: "Bia", isArchived: true)
        let visit = makeAppointment(clientID: gone.id, daysFromNow: -1, status: .booked)
        #expect(make([visit], clients: [ana, gone]).isEmpty)
    }
}
