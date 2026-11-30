//
//  CalendarNoticeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("CalendarNotice")
struct CalendarNoticeTests {
    @Test("The time-zone row comes before the sync line")
    func timeZoneFirst() {
        #expect(CalendarNotice.shown(hasError: false, showsTimeZone: true, sync: .offline) == .timeZone)
    }

    @Test("The sync line shows only when nothing else does")
    func syncAlone() {
        #expect(CalendarNotice.shown(hasError: false, showsTimeZone: false, sync: .waiting) == .sync(.waiting))
        #expect(CalendarNotice.shown(hasError: false, showsTimeZone: false, sync: nil) == nil)
    }

    @Test("A page out of date outranks no time-zone row, and the row outranks it")
    func pageOutOfDate() {
        #expect(CalendarNotice.shown(hasError: false, showsTimeZone: false, sync: .pageOutOfDate)
            == .sync(.pageOutOfDate))
        #expect(CalendarNotice.shown(hasError: false, showsTimeZone: true, sync: .pageOutOfDate) == .timeZone)
    }

    @Test("When the day could not be read, its card is the only notice")
    func errorTakesThePage() {
        #expect(CalendarNotice.shown(hasError: true, showsTimeZone: true, sync: .offline) == nil)
    }
}
