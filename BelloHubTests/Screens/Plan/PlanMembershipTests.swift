//
//  PlanMembershipTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PlanMembership")
struct PlanMembershipTests {
    private static let english = Locale(identifier: "en_US")
    private static let utc = TimeZone(identifier: "UTC") ?? .current
    /// 2026-12-04 and 2027-12-04, at noon UTC.
    private static let since = Date(timeIntervalSince1970: 1_796_385_600)
    private static let renewal = Date(timeIntervalSince1970: 1_827_921_600)

    @Test("A renewing plan: member since the month, renews on the day")
    func renews() throws {
        let membership = try #require(PlanMembership(
            state: .active(period: .yearly, expiresAt: Self.renewal, willRenew: true), since: Self.since
        ))

        #expect(membership.period == .yearly)
        #expect(membership.detail(locale: Self.english, timeZone: Self.utc)
            == "Member since December 2026 · Renews on Dec 4, 2027")
    }

    @Test("Renewal off: it says when the plan ends")
    func ends() throws {
        let membership = try #require(PlanMembership(
            state: .active(period: .monthly, expiresAt: Self.renewal, willRenew: false), since: nil
        ))

        #expect(membership.detail(locale: Self.english, timeZone: Self.utc) == "Ends on Dec 4, 2027")
    }

    @Test("A failed payment with access kept asks to update it")
    func grace() throws {
        let membership = try #require(PlanMembership(
            state: .inGracePeriod(period: .yearly, expiresAt: Self.renewal), since: Self.since
        ))

        #expect(membership.renewal == .paymentProblem)
        #expect(membership.detail(locale: Self.english) == "Your plan still works. Update your payment to keep it.")
    }

    @Test("No date known: no line")
    func nothingKnown() throws {
        let membership = try #require(PlanMembership(
            state: .active(period: .yearly, expiresAt: nil, willRenew: true), since: nil
        ))
        #expect(membership.detail(locale: Self.english) == nil)
    }

    @Test("Without an active plan there is no member card")
    func noPlan() {
        for state in [SubscriptionState.none, .unknown, .paymentIssue, .revoked] {
            #expect(PlanMembership(state: state, since: Self.since) == nil)
        }
    }
}
