//
//  NoticePriorityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("NoticePriority")
struct NoticePriorityTests {
    @Test("Only the notices that apply now are kept")
    func dropsHidden() {
        let shown = NoticePriority.ordered([
            NoticeCandidate("a", .status, when: false),
            NoticeCandidate("b", .action, when: true)
        ])
        #expect(shown == ["b"])
    }

    @Test("Safety comes before what blocks, which comes before an action, which comes before a status line")
    func ordersByLevel() {
        let shown = NoticePriority.ordered([
            NoticeCandidate("status", .status, when: true),
            NoticeCandidate("action", .action, when: true),
            NoticeCandidate("blocking", .blocking, when: true),
            NoticeCandidate("safety", .safety, when: true)
        ])
        #expect(shown == ["safety", "blocking", "action", "status"])
    }

    @Test("A tie keeps the place's own order")
    func keepsOrderOnTies() {
        let shown = NoticePriority.ordered([
            NoticeCandidate("first", .action, when: true),
            NoticeCandidate("quiet", .status, when: true),
            NoticeCandidate("second", .action, when: true)
        ])
        #expect(shown == ["first", "second", "quiet"])
    }

    @Test("Nothing to say gives an empty list")
    func empty() {
        #expect(NoticePriority.ordered([NoticeCandidate(1, .safety, when: false)]).isEmpty)
    }
}
