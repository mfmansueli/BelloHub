//
//  CalendarVisitStyleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("CalendarVisitStyle")
struct CalendarVisitStyleTests {
    @Test("A finished visit and a no-show always carry their symbol", arguments: [
        AppointmentStatus.completed, .noShow
    ])
    func historyHasSymbol(status: AppointmentStatus) {
        #expect(CalendarVisitStyle.showsSymbol(for: status, differentiatesWithoutColor: false))
        #expect(CalendarVisitStyle.showsSymbol(for: status, differentiatesWithoutColor: true))
    }

    @Test("An open visit shows its symbol only with Differentiate Without Color", arguments: [
        AppointmentStatus.booked, .confirmed
    ])
    func openVisits(status: AppointmentStatus) {
        #expect(!CalendarVisitStyle.showsSymbol(for: status, differentiatesWithoutColor: false))
        #expect(CalendarVisitStyle.showsSymbol(for: status, differentiatesWithoutColor: true))
    }

    @Test("A no-show and a finished visit differ by shape, not only by colour")
    func distinctSymbols() {
        #expect(CalendarVisitStyle.style(for: .noShow).symbol != CalendarVisitStyle.style(for: .completed).symbol)
    }
}
