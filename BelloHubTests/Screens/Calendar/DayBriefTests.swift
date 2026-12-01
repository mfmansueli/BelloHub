//
//  DayBriefTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DayBrief")
struct DayBriefTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
    private let settings = makeAvailability(breaks: [], bufferMinutes: 0)

    private func brief(
        _ day: Date = friday("00:00"), now: Date = TestClock.now, appointments: [Appointment] = [],
        blocks: [TimeBlock] = []
    ) -> DayBrief {
        let input = FreeWindows.Input(
            settings: settings, appointments: appointments, blocks: blocks, services: [], now: now
        )
        return DayBrief.make(day: day, windows: FreeWindows.windows(on: day, input, days: days), input, days: days)
    }

    private func span(_ start: String, _ end: String) -> DateInterval {
        DateInterval(start: friday(start), end: friday(end))
    }

    @Test("A working day with nothing booked is free all day")
    func allDay() {
        #expect(brief() == DayBrief(clients: 0, isToday: false, free: .allDay))
    }

    @Test("Two free stretches are listed")
    func twoStretches() {
        let visits = [makeVisit(start: friday("09:00"), minutes: 180), makeVisit(start: friday("13:00"), minutes: 180),
                      makeVisit(start: friday("18:00"))]
        #expect(brief(appointments: visits)
            == DayBrief(clients: 3, isToday: false, free: .stretches([span("12:00", "13:00"), span("16:00", "18:00")])))
    }

    @Test("Three or more are summed up with the first one's start")
    func manyStretches() {
        let visits = [makeVisit(start: friday("10:00")), makeVisit(start: friday("12:00")),
                      makeVisit(start: friday("14:00"), minutes: 300)]
        #expect(brief(appointments: visits).free == .many(count: 3, firstStart: friday("09:00")))
    }

    @Test("A day with no room left is full")
    func full() {
        #expect(brief(appointments: [makeVisit(start: friday("09:00"), minutes: 600)])
            == DayBrief(clients: 1, isToday: false, free: .full))
    }

    @Test("A day that is over says only what happened; a cancelled visit and a no-show are not counted")
    func over() {
        let wednesday = TestClock.date("2026-09-30 00:00")
        let visits = [
            makeVisit(start: TestClock.date("2026-09-30 10:00"), status: .completed),
            makeVisit(start: TestClock.date("2026-09-30 11:00"), status: .cancelled),
            makeVisit(start: TestClock.date("2026-09-30 12:00"), status: .noShow)
        ]
        #expect(brief(wednesday, appointments: visits) == DayBrief(clients: 1, isToday: false, free: .over))
        #expect(brief(TestClock.date("2026-10-01 00:00"), now: TestClock.date("2026-10-01 19:30")).free == .over)
    }

    @Test("Late today, with room earlier and too little left for a visit, the day is over, not fully booked")
    func lateToday() {
        let visits = [makeVisit(start: friday("10:00"))]
        #expect(brief(now: friday("18:30"), appointments: visits)
            == DayBrief(clients: 1, isToday: true, free: .over))
        // Booked from her first hour to her last, it is full whatever the time.
        let wholeDay = [makeVisit(start: friday("09:00"), minutes: 600)]
        #expect(brief(now: friday("18:30"), appointments: wholeDay).free == .full)
    }

    @Test("Today is not free all day once it has begun: it lists what is left from now")
    func today() {
        let result = brief(TestClock.date("2026-10-01 00:00"))
        #expect(result.isToday)
        guard case .stretches(let stretches) = result.free else {
            Issue.record("expected the stretches left today, got \(result.free)")
            return
        }
        #expect(stretches.count == 1)
        #expect(stretches.first.map { $0.start >= TestClock.now } == true)
        #expect(stretches.first?.end == TestClock.date("2026-10-01 19:00"))
    }

    @Test("A day off says so, with the visits she booked on it counted")
    func dayOff() {
        let monday = TestClock.date("2026-10-05 00:00")
        #expect(brief(monday) == DayBrief(clients: 0, isToday: false, free: .dayOff))
        let visit = makeVisit(start: TestClock.date("2026-10-05 10:00"))
        #expect(brief(monday, appointments: [visit]) == DayBrief(clients: 1, isToday: false, free: .dayOff))
    }

    @Test("A block on an empty day means it is not free all day")
    func blocked() {
        let result = brief(blocks: [makeBlock(start: friday("09:00"), minutes: 180)])
        #expect(result.free == .stretches([span("12:00", "19:00")]))
    }
}
