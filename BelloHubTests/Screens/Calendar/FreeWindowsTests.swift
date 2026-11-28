//
//  FreeWindowsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FreeWindows")
struct FreeWindowsTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)

    private func windows(
        on day: Date = friday("00:00"), now: Date = TestClock.now, appointments: [Appointment] = [],
        blocks: [TimeBlock] = [], services: [Service] = [],
        settings: AvailabilitySettings = makeAvailability(breaks: [], bufferMinutes: 0)
    ) -> [DateInterval] {
        FreeWindows.windows(
            on: day,
            FreeWindows.Input(settings: settings, appointments: appointments, blocks: blocks, services: services,
                              now: now),
            days: days
        ).map(\.interval)
    }

    private func span(_ start: String, _ end: String) -> DateInterval {
        DateInterval(start: friday(start), end: friday(end))
    }

    @Test("A free working day is one stretch, opening to closing")
    func freeDay() {
        #expect(windows() == [span("09:00", "19:00")])
    }

    @Test("Visits, her breaks and her blocks split the day")
    func split() {
        let visit = makeVisit(start: friday("10:00"))
        let block = makeBlock(start: friday("16:00"), minutes: 60)
        #expect(windows(appointments: [visit], blocks: [block], settings: makeAvailability(bufferMinutes: 0)) == [
            span("09:00", "10:00"), span("11:00", "12:30"), span("13:30", "16:00"), span("17:00", "19:00")
        ])
    }

    @Test("A gap her shortest service does not fit in is not free; with a shorter service it is")
    func shortestService() {
        let visits = [makeVisit(start: friday("09:00")), makeVisit(start: friday("10:30"), minutes: 510)]
        #expect(windows(appointments: visits).isEmpty)
        let services = [Service(name: "Brows", durationMinutes: 30), Service(name: "Peel", durationMinutes: 90)]
        #expect(windows(appointments: visits, services: services) == [span("10:00", "10:30")])
        #expect(FreeWindows.shortestService(services)?.name == "Brows")
    }

    @Test("A stretch begins at its first bookable start: after the time between clients")
    func buffer() {
        let visit = makeVisit(start: friday("10:00"))
        let result = windows(appointments: [visit], settings: makeAvailability(breaks: [], bufferMinutes: 15))
        #expect(result.last?.start == friday("11:15"))
        #expect(result.last?.end == friday("19:00"))
    }

    @Test("A cancelled visit and a no-show leave their time free")
    func cancelledFree() {
        let visits = [
            makeVisit(start: friday("10:00"), status: .cancelled), makeVisit(start: friday("14:00"), status: .noShow)
        ]
        #expect(windows(appointments: visits) == [span("09:00", "19:00")])
    }

    @Test("Today the free time starts from now on, at a time she can book")
    func today() throws {
        let today = TestClock.date("2026-10-01 00:00")
        let result = FreeWindows.windows(
            on: today,
            FreeWindows.Input(settings: makeAvailability(breaks: [], bufferMinutes: 0), appointments: [], blocks: [],
                              services: [], now: TestClock.date("2026-10-01 12:10")),
            days: days
        )
        let first = try #require(result.first)
        #expect(first.interval.start >= TestClock.date("2026-10-01 12:10"))
        #expect(first.interval.start == first.firstStart)
        #expect(result.last?.interval.end == TestClock.date("2026-10-01 19:00"))
    }

    @Test("A day that is over, a day she does not work and a day she closed have no free time")
    func noFreeTime() {
        #expect(windows(on: TestClock.date("2026-09-30 00:00")).isEmpty, "past")
        #expect(windows(on: TestClock.date("2026-10-05 00:00")).isEmpty, "Monday")
        let closed = makeAvailability(
            breaks: [],
            daysOff: [DayOff(id: UUID(), startDate: friday("00:00"), endDate: friday("00:00"), kind: .vacation)],
            bufferMinutes: 0
        )
        #expect(windows(settings: closed).isEmpty, "a closed date")
    }

    @Test("A tap books the start at or before it, or the first one")
    func startNearATap() {
        let window = FreeWindow(
            interval: span("09:00", "12:00"), starts: [friday("09:00"), friday("10:00"), friday("11:00")]
        )
        #expect(window.start(near: friday("10:40")) == friday("10:00"))
        #expect(window.start(near: friday("08:00")) == friday("09:00"))
        #expect(window.start(near: friday("11:59")) == friday("11:00"))
        #expect(window.firstStart == friday("09:00"))
    }
}
