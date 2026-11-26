//
//  SubscriptionState.swift
//  BelloHub
//

import Foundation

/// Where her Bello Hub Pro subscription stands, as the App Store's signed data proves it on this iPhone (D59:
/// `EntitlementRules`, `DeviceSubscriptionVerifier`). Read by the registration gate (`hasActivePlan`) and by the Plan
/// screen. The server does not know it (D59 replaces the server verification of D33).
enum SubscriptionState: Equatable, Sendable {
    /// Not looked up yet (the store has not answered).
    case unknown
    /// No plan.
    case none
    /// A plan that renews, or that runs until `expiresAt` when renewal is off.
    case active(period: PlanPeriod, expiresAt: Date?, willRenew: Bool)
    /// A plan whose last payment failed: Apple keeps access for a while and asks her to fix the card.
    case inGracePeriod(period: PlanPeriod, expiresAt: Date?)
    /// Her plan's payment failed and Apple keeps retrying with no grace period (billing retry): no access until the
    /// payment goes through, which she fixes in her Apple Account, not by buying again.
    case paymentIssue
    /// Apple refunded or revoked her plan: no access; she can subscribe again.
    case revoked

    var hasActivePlan: Bool {
        switch self {
        case .active, .inGracePeriod: true
        case .unknown, .none, .paymentIssue, .revoked: false
        }
    }

    var period: PlanPeriod? {
        switch self {
        case .active(let period, _, _), .inGracePeriod(let period, _): period
        case .unknown, .none, .paymentIssue, .revoked: nil
        }
    }

    /// Buying is the way forward: not while a plan runs, and not while Apple retries her payment (a second purchase
    /// would not fix the card).
    var canSubscribe: Bool {
        switch self {
        case .none, .revoked: true
        case .unknown, .active, .inGracePeriod, .paymentIssue: false
        }
    }
}
