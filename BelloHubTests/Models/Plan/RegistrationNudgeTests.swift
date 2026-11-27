//
//  RegistrationNudgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RegistrationNudge (FT-12)")
struct RegistrationNudgeTests {
    private func makeUsage(_ used: Int, plan: Bool = false) -> RegistrationUsage {
        RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: plan))
    }

    @Test("The Clients line shows from the first registration, never with a plan or before the plan is known",
          arguments: [(0, false, true, false), (1, false, true, true), (7, false, true, true), (12, false, true, true),
                      (5, true, true, false), (5, false, false, false)])
    func clientsLine(used: Int, plan: Bool, known: Bool, shows: Bool) {
        #expect(RegistrationNudge.showsClientsLine(makeUsage(used, plan: plan), planKnown: known) == shows)
    }

    @Test("Home's card shows once 3 or fewer are left, and says when all are used",
          arguments: [(6, nil), (7, 3), (8, 2), (9, 1), (10, 0), (14, 0)] as [(Int, Int?)])
    func homeCard(used: Int, remaining: Int?) {
        let card = RegistrationNudge.homeCard(makeUsage(used), planKnown: true, dismissals: [], now: TestClock.now)
        #expect(card?.remaining == remaining)
        if used >= 10 { #expect(card == .usedUp) }
    }

    @Test("No card with a plan or while the plan is not known")
    func noCardWithPlan() {
        #expect(RegistrationNudge.homeCard(makeUsage(9, plan: true), planKnown: true, dismissals: [],
                                           now: TestClock.now) == nil)
        #expect(RegistrationNudge.homeCard(makeUsage(9), planKnown: false, dismissals: [], now: TestClock.now) == nil)
    }

    @Test("Put away at 3 left, it stays away at 3 and comes back at 2")
    func dismissedPerCount() {
        let dismissals = RegistrationNudge.dismissing(.fewLeft(remaining: 3), in: [], now: TestClock.now)

        #expect(RegistrationNudge.homeCard(makeUsage(7), planKnown: true, dismissals: dismissals,
                                           now: TestClock.days(90)) == nil)
        #expect(RegistrationNudge.homeCard(makeUsage(8), planKnown: true, dismissals: dismissals,
                                           now: TestClock.now) == .fewLeft(remaining: 2))
    }

    @Test("Put away once all are used, it comes back after 30 days")
    func usedUpComesBack() {
        let dismissals = RegistrationNudge.dismissing(.usedUp, in: [], now: TestClock.now)

        #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, dismissals: dismissals,
                                           now: TestClock.days(29)) == nil)
        #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, dismissals: dismissals,
                                           now: TestClock.days(30)) == .usedUp)
    }

    @Test("Putting the same count away again keeps one dismissal, the latest")
    func oneDismissalPerCount() {
        let first = RegistrationNudge.dismissing(.usedUp, in: [], now: TestClock.now)
        let again = RegistrationNudge.dismissing(.usedUp, in: first, now: TestClock.days(31))

        #expect(again == [RegistrationNudge.Dismissal(remaining: 0, at: TestClock.days(31))])
    }
}
