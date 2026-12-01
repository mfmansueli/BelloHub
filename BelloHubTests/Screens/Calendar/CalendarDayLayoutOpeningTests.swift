//
//  CalendarDayLayoutOpeningTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarDayLayout opening")
struct CalendarDayLayoutOpeningTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo)

    /// A day shown from 08:00 to 20:00 (index 0 is 08:00); she works Tuesday to Saturday.
    private func layout(appointments: [Appointment] = [], day: String = "2026-10-02") -> CalendarDayLayout {
        CalendarDayLayout.make(
            day: TestClock.date("\(day) 00:00"), appointments: appointments, blocks: [],
            scale: CalendarDayLayout.Scale(
                settings: makeAvailability(), visible: CalendarDayLayout.VisibleMinutes(start: 8 * 60, end: 20 * 60),
                days: days
            )
        )
    }

    @Test("An empty working day opens at its top, where Add an appointment is, today and on another day")
    func emptyDay() {
        let empty = layout()
        #expect(empty.showsNextStepAbove)
        #expect(empty.opening(now: friday("11:00"), isToday: true) == .top)
        #expect(empty.opening(now: friday("11:00"), isToday: false) == .top)
    }

    @Test("A day she does not work opens at its top, with or without a visit")
    func closedDay() {
        let sunday = TestClock.date("2026-10-04 10:00")
        #expect(layout(day: "2026-10-04").opening(now: sunday, isToday: true) == .top)
        let withVisit = layout(appointments: [makeVisit(start: sunday)], day: "2026-10-04")
        #expect(withVisit.isClosed && withVisit.showsNextStepAbove)
        #expect(withVisit.opening(now: sunday, isToday: false) == .top)
    }

    @Test("A day with visits opens an hour before now today, otherwise at its first visit")
    func dayWithVisits() {
        let result = layout(appointments: [makeVisit(start: friday("14:00"))])
        #expect(!result.showsNextStepAbove)
        #expect(result.opening(now: friday("11:30"), isToday: true) == .hour(2)) // 10:00
        #expect(result.opening(now: friday("11:30"), isToday: false) == .hour(6)) // 14:00
        // Today, but before the shown hours: the first visit.
        #expect(result.opening(now: friday("06:00"), isToday: true) == .hour(6))
    }

    @Test("A cancelled visit leaves the day empty, so it opens at its top")
    func cancelledOnly() {
        let result = layout(appointments: [makeVisit(start: friday("14:00"), status: .cancelled)])
        #expect(result.opening(now: friday("11:30"), isToday: true) == .top)
    }
}
