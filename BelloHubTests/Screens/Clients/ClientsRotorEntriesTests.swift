//
//  ClientsRotorEntriesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientsRotorEntries")
struct ClientsRotorEntriesTests {
    private let english = Locale(identifier: "en_US")
    private let glow = makeService(name: "Glow Facial", followUpWeeks: 4)

    private func list(_ clients: [Client], _ appointments: [Appointment] = []) -> ClientList {
        ClientListBuilder.build(
            clients: clients, appointments: appointments, services: [glow], now: TestClock.now,
            calendar: TestClock.calendar()
        )
    }

    @Test("The Allergies rotor stops on the clients she noted an allergy for, in list order, saying what she wrote")
    func allergies() {
        var bia = makeListedClient(name: "Bia Souza")
        bia.allergies = ["Latex", "Fragrance"]
        var ana = makeListedClient(name: "Ana Costa")
        ana.allergies = ["Nickel"]
        let none = makeListedClient(name: "Carla Dias")
        let entries = list([bia, none, ana]).entries
        let stops = ClientsRotorEntries.allergies(entries, locale: english)
        #expect(stops.map(\.id) == entries.filter { !$0.client.allergies.isEmpty }.map(\.id))
        #expect(Set(stops.map(\.label)) == ["Bia Souza, Latex, Fragrance", "Ana Costa, Nickel"])
    }

    @Test("A blank allergy entry is not a stop; the stops follow a search or a filter, never the whole list")
    func blankAndFiltered() {
        var blank = makeListedClient(name: "Ana Costa")
        blank.allergies = ["  "]
        var bia = makeListedClient(name: "Bia Souza")
        bia.allergies = ["Latex"]
        let entries = list([blank, bia]).entries
        #expect(ClientsRotorEntries.allergies(entries, locale: english).map(\.label) == ["Bia Souza, Latex"])
        #expect(ClientsRotorEntries.allergies(entries.filter { $0.client.name == "Ana Costa" }, locale: english)
            .isEmpty)
    }

    @Test("The Cancels often rotor holds the clients the row marks so (HabitsCalculator's rule), by name")
    func cancelsOften() {
        let often = makeListedClient(name: "Often")
        let fine = makeListedClient(name: "Fine")
        let done = (0..<4).map { makeAppointment(clientID: often.id, daysFromNow: -120 + $0) }
        let missed = (0..<4).map {
            makeAppointment(clientID: often.id, daysFromNow: -60 + $0, status: .cancelled, cancelledBy: .client)
        }
        let result = list([often, fine], done + missed)
        let stops = ClientsRotorEntries.cancelsOften(result.entries, locale: english)
        #expect(stops.map(\.label) == result.entries.filter(\.habits.cancelsOften).map(\.client.name))
        #expect(stops.map(\.label) == ["Often"])
    }
}
