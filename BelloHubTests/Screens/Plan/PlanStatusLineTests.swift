//
//  PlanStatusLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PlanStatusLine")
struct PlanStatusLineTests {
    private static let english = Locale(identifier: "en")

    private static func allowance(used: Int) -> PlanAllowance? {
        PlanAllowance(
            usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: false)),
            state: .none, mode: .plan
        )
    }

    private static func text(_ line: PlanStatusLine?) -> String? {
        line.map { String(localized: $0.text(locale: english).localized(in: english)) }
    }

    @Test("Without a plan each door says its own line")
    func doors() {
        let forms = PlanStatusLine(door: .forms, state: .none, allowance: nil)
        #expect(forms == .forms)
        #expect(Self.text(forms) == "Your forms are part of Pro")

        let limit = PlanStatusLine(door: .registrationLimit, state: .none, allowance: nil)
        #expect(limit == .limitReached(limit: 10))
        #expect(Self.text(limit) == "Your 10 free registrations are used up")

        let more = PlanStatusLine(door: .plan, state: .none, allowance: Self.allowance(used: 1))
        #expect(Self.text(more) == "9 of 10 free registrations left")
    }

    @Test("From More, before the count is read, there is no line rather than a wrong number")
    func unknownCount() {
        #expect(PlanStatusLine(door: .plan, state: .none, allowance: nil) == nil)
    }

    @Test("A plan that is not simply 'none' says where it stands, from every door")
    func states() {
        for door in [PlanDoor.plan, .registrationLimit, .forms] {
            #expect(PlanStatusLine(door: door, state: .unknown, allowance: nil) == .checking)
            #expect(PlanStatusLine(door: door, state: .paymentIssue, allowance: nil) == .paymentIssue)
            #expect(PlanStatusLine(door: door, state: .revoked, allowance: nil) == .revoked)
        }
        #expect(Self.text(.paymentIssue) == "Payment failed")
        #expect(Self.text(.revoked) == "Plan refunded")
    }

    @Test("An active plan has no line: it shows the member card")
    func active() {
        let active = SubscriptionState.active(period: .yearly, expiresAt: nil, willRenew: true)
        #expect(PlanStatusLine(door: .plan, state: active, allowance: nil) == nil)
        #expect(PlanStatusLine(door: .plan, state: .inGracePeriod(period: .monthly, expiresAt: nil), allowance: nil)
            == nil)
    }
}
