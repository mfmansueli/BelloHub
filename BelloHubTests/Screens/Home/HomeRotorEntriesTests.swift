//
//  HomeRotorEntriesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HomeRotorEntries")
struct HomeRotorEntriesTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "BRL", firstWeekday: 2
    )

    private func digest(_ visits: [Appointment], clients: [Client]) -> AgendaDigest {
        AgendaDigest.make(
            AgendaDigest.Input(
                appointments: visits, clients: clients, services: [], blocks: [],
                availability: makeAvailability(), prefs: .standard, now: TestClock.now
            ),
            days: days
        )
    }

    @Test("The Appointments rotor stops on the next visit, then the rest of today, in time order")
    func nextThenRest() {
        let ana = makeClient(name: "Ana Costa")
        let bia = makeClient(name: "Beatriz Lima")
        let first = makeVisit(clientID: ana.id, start: TestClock.date("2026-10-01 13:00"))
        let second = makeVisit(clientID: bia.id, start: TestClock.date("2026-10-01 15:00"), serviceName: "Peel")
        let entries = HomeRotorEntries.visits(digest([second, first], clients: [ana, bia]), formatters: formatters)
        #expect(entries.map(\.id) == [HomeRotorEntries.stopID(first.id), HomeRotorEntries.stopID(second.id)])
        #expect(entries[0].label.hasPrefix("1:00") && entries[0].label.contains("Ana Costa"))
        #expect(entries[1].label.contains("Beatriz Lima") && entries[1].label.hasSuffix("Peel"))
    }

    @Test("A next visit on another day says its day first")
    func nextOnAnotherDay() {
        let ana = makeClient(name: "Ana Costa")
        let friday = makeVisit(clientID: ana.id, start: friday("10:00"))
        let entries = HomeRotorEntries.visits(digest([friday], clients: [ana]), formatters: formatters)
        #expect(entries.count == 1)
        #expect(entries[0].label.hasPrefix("Friday, October 2"))
    }

    @Test("A clear day has no stop, so Home offers no empty rotor")
    func clearDay() {
        #expect(HomeRotorEntries.visits(digest([], clients: []), formatters: formatters).isEmpty)
    }
}
