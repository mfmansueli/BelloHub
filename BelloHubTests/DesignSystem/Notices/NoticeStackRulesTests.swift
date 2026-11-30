//
//  NoticeStackRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("NoticeStackRules")
struct NoticeStackRulesTests {
    @Test("Closed, only the first notice shows")
    func closedShowsFirst() {
        #expect(NoticeStackRules.shown([1, 2, 3], isExpanded: false) == [1])
    }

    @Test("Open, every notice shows in the caller's order")
    func openShowsAll() {
        #expect(NoticeStackRules.shown([3, 1, 2], isExpanded: true) == [3, 1, 2])
    }

    @Test("The count line shows only with more than one notice")
    func toggle() {
        #expect(!NoticeStackRules.offersToggle(count: 0))
        #expect(!NoticeStackRules.offersToggle(count: 1))
        #expect(NoticeStackRules.offersToggle(count: 2))
    }

    @Test("No notices, nothing shows")
    func empty() {
        #expect(NoticeStackRules.shown([Int](), isExpanded: false).isEmpty)
    }
}
