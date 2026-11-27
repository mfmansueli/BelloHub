//
//  CalendarRotorEntriesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarRotorEntries")
struct CalendarRotorEntriesTests {
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "BRL", firstWeekday: 2
    )

    /// Friday 2026-10-02, 08:00 to 20:00 shown; she works 09:00 to 19:00 with lunch 12:30 to 13:30.
    private func layout(appointments: [Appointment] = [], day: String = "2026-10-02") -> CalendarDayLayout {
        CalendarDayLayout.make(
            day: TestClock.date("\(day) 00:00"), appointments: appointments, blocks: [],
            scale: CalendarDayLayout.Scale(
                settings: makeAvailability(), visible: CalendarDayLayout.VisibleMinutes(start: 8 * 60, end: 20 * 60),
                days: CalendarDays(timeZone: TestClock.saoPaulo)
            )
        )
    }

    @Test("The Appointments rotor goes visit to visit in time order, whatever order they come in")
    func visitsInTimeOrder() {
        let late = makeVisit(start: friday("15:00"), serviceName: "Deep Cleansing")
        let early = makeVisit(start: friday("09:00"))
        let entries = CalendarRotorEntries.visits(
            [late, early], clientName: { $0.id == early.id ? "Ana Costa" : "Beatriz Lima" }, formatters: formatters,
            withDay: false
        )
        #expect(entries.map(\.id) == [early.id.uuidString, late.id.uuidString])
        #expect(entries[0].label.hasPrefix("9:00"))
        #expect(entries[0].label.contains("Ana Costa") && entries[0].label.contains("Glow Facial"))
        #expect(entries[1].label.contains("Beatriz Lima") && entries[1].label.contains("Deep Cleansing"))
    }

    @Test("On the week each stop says its day first; a stop never reads a middle dot or an isolate mark")
    func weekStopsSayTheDay() {
        let visit = makeVisit(start: friday("10:00"), serviceName: "Glow · Facial")
        let entry = CalendarRotorEntries.visits(
            [visit], clientName: { _ in "\u{2068}Ana Costa\u{2069}" }, formatters: formatters, withDay: true
        )[0]
        #expect(entry.label.hasPrefix("Friday, October 2"))
        #expect(!entry.label.contains("·"))
        #expect(!entry.label.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) })
    }

    @Test("A visit with no client name found still has a stop, without an empty part")
    func unknownName() {
        let entry = CalendarRotorEntries.visits(
            [makeVisit(start: friday("10:00"))], clientName: { _ in "" }, formatters: formatters, withDay: false
        )[0]
        #expect(!entry.label.contains(", ,"))
        #expect(entry.label.contains("Glow Facial"))
    }

    @Test("Free hours are the whole working hours still free, in order, each the hour row's id")
    func freeTimes() {
        let visit = makeVisit(start: friday("10:30"), minutes: 30)
        let result = layout(appointments: [visit])
        let entries = CalendarRotorEntries.freeTimes(result, now: TestClock.now, formatters: formatters)
        // 08:00 is outside her hours, 10:00 has the visit, 12:00 and 13:00 touch lunch.
        #expect(entries.map(\.id) == [9, 11, 14, 15, 16, 17, 18].map { CalendarRotorEntries.hourID($0 - 8) })
        #expect(entries.first?.label.hasPrefix("9:00") == true)
    }

    @Test("An empty, closed or past day has no free time to offer")
    func noFreeTimes() {
        #expect(CalendarRotorEntries.freeTimes(layout(day: "2026-10-04"), now: TestClock.now, formatters: formatters)
            .isEmpty)
        #expect(CalendarRotorEntries.freeTimes(layout(), now: friday("21:00"), formatters: formatters).isEmpty)
        #expect(CalendarRotorEntries.visits([], clientName: { _ in "" }, formatters: formatters, withDay: true).isEmpty)
    }
}
