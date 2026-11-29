//
//  PlanAllowanceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PlanAllowance")
struct PlanAllowanceTests {
    private func makeUsage(_ used: Int, plan: Bool = false) -> RegistrationUsage {
        RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: plan))
    }

    private func makeAllowance(
        _ used: Int, state: SubscriptionState = .none, mode: PlanViewModel.Mode = .plan
    ) -> PlanAllowance? {
        PlanAllowance(usage: makeUsage(used), state: state, mode: mode)
    }

    @Test("A new account (a read 0) gets the full ring and 'to use'")
    func noneUsed() throws {
        let allowance = try #require(makeAllowance(0))
        #expect(allowance.remaining == 10 && allowance.limit == 10)
        #expect(allowance.fraction == 1)
        #expect(allowance.caption == .unused)
        #expect(allowance.captionText.key == "plan.registrations.unused")
    }

    @Test("Some used: the ring shows what is left", arguments: [(1, 9), (4, 6), (9, 1)])
    func someUsed(used: Int, left: Int) throws {
        let allowance = try #require(makeAllowance(used))
        #expect(allowance.remaining == left)
        #expect(abs(allowance.fraction - Double(left) / 10) < 0.000_1)
        #expect(allowance.caption == .left)
        #expect(allowance.captionText.key == "plan.registrations.left")
    }

    @Test("All used, or more (registered before the limit existed): an empty ring and 'you've used all'")
    func allUsed() throws {
        for used in [10, 14] {
            let allowance = try #require(makeAllowance(used))
            #expect(allowance.remaining == 0 && allowance.fraction == 0)
            #expect(allowance.caption == .usedUp)
            #expect(allowance.captionText.key == "plan.registrations.usedUp")
        }
    }

    @Test("No ring before the count is read: unknown is not 0 used")
    func unknownShowsNothing() {
        #expect(PlanAllowance(usage: .unknown, state: .none, mode: .plan) == nil)
        #expect(PlanAllowance(usage: nil, state: .none, mode: .plan) == nil)
    }

    @Test("No ring in the paywall, with a plan, or in any state other than 'no plan'")
    func otherStates() {
        #expect(makeAllowance(4, mode: .paywall) == nil)
        #expect(PlanAllowance(usage: makeUsage(4, plan: true), state: .none, mode: .plan) == nil)
        let states: [SubscriptionState] = [
            .unknown, .active(period: .monthly, expiresAt: nil, willRenew: true),
            .inGracePeriod(period: .yearly, expiresAt: nil), .paymentIssue, .revoked
        ]
        for state in states {
            #expect(makeAllowance(4, state: state) == nil, "\(state)")
        }
    }
}
