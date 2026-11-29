//
//  CalendarPagingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarPaging")
struct CalendarPagingTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
    private var thursday: Date { TestClock.date("2026-10-01 00:00") }

    private func day(_ text: String) -> Date {
        TestClock.date("\(text) 00:00")
    }

    @Test("A day's page is its start; a week's page is its first day, by her week start")
    func pageOfADay() {
        #expect(CalendarPaging.page(of: TestClock.date("2026-10-01 15:40"), mode: .day, days: days) == thursday)
        #expect(CalendarPaging.page(of: thursday, mode: .week, days: days) == day("2026-09-28"))
        let sundayWeeks = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 1)
        #expect(CalendarPaging.page(of: thursday, mode: .week, days: sundayWeeks) == day("2026-09-27"))
    }

    @Test("The pages are a year each side of the anchor, in time order, one day or one week apart")
    func pagesAround() {
        let dayPages = CalendarPaging.pages(around: thursday, mode: .day, days: days)
        #expect(dayPages.count == 2 * CalendarPaging.dayRadius + 1)
        #expect(dayPages[CalendarPaging.dayRadius] == thursday)
        #expect(dayPages[CalendarPaging.dayRadius + 1] == day("2026-10-02"))
        #expect(dayPages == dayPages.sorted())
        let weekPages = CalendarPaging.pages(around: thursday, mode: .week, days: days)
        #expect(weekPages.count == 2 * CalendarPaging.weekRadius + 1)
        #expect(weekPages[CalendarPaging.weekRadius] == day("2026-09-28"))
        #expect(weekPages[CalendarPaging.weekRadius + 1] == day("2026-10-05"))
        #expect(CalendarPaging.weeks(around: thursday, days: days) == weekPages)
    }

    @Test("The next or previous page is a page turn; the same page is nothing; anything further is a jump")
    func changes() {
        #expect(CalendarPaging.change(from: thursday, to: thursday, mode: .day, days: days) == .none)
        #expect(CalendarPaging.change(from: thursday, to: day("2026-10-02"), mode: .day, days: days)
            == .page(forward: true))
        #expect(CalendarPaging.change(from: thursday, to: day("2026-09-30"), mode: .day, days: days)
            == .page(forward: false))
        #expect(CalendarPaging.change(from: thursday, to: day("2026-10-03"), mode: .day, days: days) == .jump)
        // The week mode: another day of the same week stays on its page.
        #expect(CalendarPaging.change(from: thursday, to: day("2026-10-04"), mode: .week, days: days) == .none)
        #expect(CalendarPaging.change(from: thursday, to: day("2026-10-05"), mode: .week, days: days)
            == .page(forward: true))
        #expect(CalendarPaging.change(from: thursday, to: day("2026-09-21"), mode: .week, days: days)
            == .page(forward: false))
        // The Sunday that ends the week before that one is two pages away.
        #expect(CalendarPaging.change(from: thursday, to: day("2026-09-20"), mode: .week, days: days) == .jump)
    }

    @Test("A day near the anchor keeps the pages; one at their edge or beyond them needs a new anchor")
    func newAnchor() {
        #expect(!CalendarPaging.needsNewAnchor(for: day("2026-11-15"), anchor: thursday, mode: .day, days: days))
        let lastPage = days.adding(days: CalendarPaging.dayRadius, to: thursday)
        #expect(CalendarPaging.needsNewAnchor(for: lastPage, anchor: thursday, mode: .day, days: days))
        #expect(CalendarPaging.needsNewAnchor(for: day("2028-01-10"), anchor: thursday, mode: .day, days: days))
        #expect(!CalendarPaging.needsNewAnchor(for: day("2027-06-10"), anchor: thursday, mode: .week, days: days))
    }

    @Test("A week swipe keeps the weekday; a step is a day or a week by the mode")
    func steps() {
        #expect(CalendarPaging.sameWeekday(as: thursday, weeksAway: 1, days: days) == day("2026-10-08"))
        #expect(CalendarPaging.sameWeekday(as: thursday, weeksAway: -2, days: days) == day("2026-09-17"))
        #expect(CalendarPaging.step(thursday, by: -1, mode: .day, days: days) == day("2026-09-30"))
        #expect(CalendarPaging.step(thursday, by: 1, mode: .week, days: days) == day("2026-10-08"))
    }

    @Test("A day that changes its clocks is still one page: the next page starts at the next midnight",
          arguments: ZoneDay.all)
    func clockChangeDays(_ zone: ZoneDay) {
        let zoneDays = CalendarDays(timeZone: TimeZone(identifier: zone.zone) ?? .gmt, firstWeekday: 2)
        let pages = CalendarPaging.pages(around: zone.midnight, mode: .day, days: zoneDays)
        let next = pages[CalendarPaging.dayRadius + 1]
        #expect(zone.calendar.component(.hour, from: next) == 0)
        #expect(next.timeIntervalSince(zone.midnight) == TimeInterval(zone.dayHours * 3_600))
        #expect(
            CalendarPaging.change(from: zone.midnight, to: next, mode: .day, days: zoneDays) == .page(forward: true)
        )
    }
}
