//
//  HomeNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("HomeNotices")
struct HomeNoticesTests {
    @Test("A quiet day has nothing under the greeting")
    func nothing() {
        #expect(HomeNotices.ordered(sync: nil, hoursFailed: false, showsTimeZone: false).isEmpty)
    }

    @Test("What waits for her choice comes before the offline line")
    func choicesFirst() {
        let notices = HomeNotices.ordered(sync: .offline, hoursFailed: true, showsTimeZone: true)
        #expect(notices == [.timeZone, .hoursFailed, .sync(.offline)])
    }

    @Test("A page out of date waits for her like the other actions, after them")
    func pageOutOfDate() {
        let notices = HomeNotices.ordered(sync: .pageOutOfDate, hoursFailed: true, showsTimeZone: false)
        #expect(notices == [.hoursFailed, .sync(.pageOutOfDate)])
    }

    @Test("With the time zone, the page offer waits behind it, so Home shows one notice and +1 (IN-10)")
    func pageBehindTimeZone() {
        let notices = HomeNotices.ordered(sync: nil, hoursFailed: false, showsTimeZone: true, page: .needsLink)
        #expect(notices == [.timeZone, .page(.needsLink)])
    }

    @Test("A page that failed to go online blocks, so it leads")
    func failedPageLeads() {
        let notices = HomeNotices.ordered(sync: .offline, hoursFailed: false, showsTimeZone: true, page: .failed)
        #expect(notices == [.page(.failed), .timeZone, .sync(.offline)])
    }

    @Test("Offline alone is the one line")
    func offlineAlone() {
        #expect(HomeNotices.ordered(sync: .waiting, hoursFailed: false, showsTimeZone: false) == [.sync(.waiting)])
    }
}
