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

    // MARK: - Held new clients (D61)

    private func makeHeld(_ ids: [String]) -> HeldNewClients {
        HeldNewClients(requestIDs: ids, count: ids.count, value: 240, currencyCode: "BRL")
    }

    @Test("New clients waiting take the place of 'free registrations used'")
    func heldWins() {
        let held = makeHeld(["req-a", "req-b"])
        let card = RegistrationNudge.homeCard(makeUsage(10), planKnown: true, held: held, dismissals: [],
                                              now: TestClock.now)
        #expect(card == .held(held))
        #expect(card?.remaining == 0)
    }

    @Test("Put away, the held card stays away for the same requests and comes back when a new one arrives")
    func heldComesBackForANewRequest() {
        let dismissals = RegistrationNudge.dismissing(.held(makeHeld(["req-a", "req-b"])), in: [], now: TestClock.now)
        #expect(dismissals.first?.requestIDs == ["req-a", "req-b"])

        // The same requests, or fewer (one answered): still away, and the plain card does not step in.
        for ids in [["req-a", "req-b"], ["req-b"]] {
            #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, held: makeHeld(ids),
                                               dismissals: dismissals, now: TestClock.days(1)) == nil)
        }
        #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, dismissals: dismissals,
                                           now: TestClock.days(1)) == nil)
        let newer = makeHeld(["req-b", "req-c"])
        #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, held: newer, dismissals: dismissals,
                                           now: TestClock.days(1)) == .held(newer))
    }

    @Test("'Free registrations used' put away does not hide new clients waiting")
    func usedUpDismissalKeepsHeld() {
        let dismissals = RegistrationNudge.dismissing(.usedUp, in: [], now: TestClock.now)
        let held = makeHeld(["req-a"])
        #expect(RegistrationNudge.homeCard(makeUsage(10), planKnown: true, held: held, dismissals: dismissals,
                                           now: TestClock.now) == .held(held))
    }

    @Test("A dismissal saved before held requests existed still reads")
    func oldDismissalDecodes() throws {
        let data = Data(#"[{"remaining":0,"at":0}]"#.utf8)
        let dismissals = try JSONDecoder().decode([RegistrationNudge.Dismissal].self, from: data)
        #expect(dismissals.first?.requestIDs == nil && dismissals.first?.remaining == 0)
    }
}
