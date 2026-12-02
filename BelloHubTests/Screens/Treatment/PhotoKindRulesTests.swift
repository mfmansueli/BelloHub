//
//  PhotoKindRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoKindRules")
struct PhotoKindRulesTests {
    @Test("The first photo of a visit is a Before, also with a plan")
    func first() {
        #expect(PhotoKindRules.suggested(existing: [], hasSessionPlan: false) == .before)
        #expect(PhotoKindRules.suggested(existing: [], hasSessionPlan: true) == .before)
        #expect(PhotoKindRules.suggested(existing: [.progress], hasSessionPlan: true) == .before)
    }

    @Test("Once a Before exists, the next is an After")
    func after() {
        #expect(PhotoKindRules.suggested(existing: [.before], hasSessionPlan: false) == .after)
        #expect(PhotoKindRules.suggested(existing: [.before], hasSessionPlan: true) == .after)
        #expect(PhotoKindRules.suggested(existing: [.before, .before], hasSessionPlan: true) == .after)
    }

    @Test("With both, Progress is proposed only to a client in a plan of several sessions")
    func progress() {
        #expect(PhotoKindRules.suggested(existing: [.before, .after], hasSessionPlan: true) == .progress)
        #expect(PhotoKindRules.suggested(existing: [.before, .after], hasSessionPlan: false) == .after)
    }

    @Test("A plan counts while it runs and has more than one session")
    func plans() {
        func plan(sessions: Int, ending: SessionPlanEnding? = nil) -> SessionPlan {
            SessionPlan(
                clientID: UUID(), name: "Peeling", totalSessions: sessions, intervalWeeks: 4, startDate: TestClock.now,
                remindToRebook: false, ending: ending
            )
        }
        #expect(!PhotoKindRules.hasSessionPlan([]))
        #expect(!PhotoKindRules.hasSessionPlan([plan(sessions: 1)]))
        #expect(!PhotoKindRules.hasSessionPlan([plan(sessions: 6, ending: SessionPlanEnding.allCases.first)]))
        #expect(PhotoKindRules.hasSessionPlan([plan(sessions: 1), plan(sessions: 6)]))
    }
}
