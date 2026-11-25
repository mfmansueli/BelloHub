//
//  FakeSubscriptionStatus.swift
//  BelloHubTests
//

@testable import BelloHub

/// A subscription state a test flips by hand: no plan by default, a plan when `hasActivePlan` is set.
@MainActor
final class FakeSubscriptionStatus: SubscriptionStatusProviding {
    var hasActivePlan: Bool
    /// False plays the first instant of a launch, before the plan was read (D61).
    var knowsPlan: Bool

    init(hasActivePlan: Bool = false, knowsPlan: Bool = true) {
        self.hasActivePlan = hasActivePlan
        self.knowsPlan = knowsPlan
    }
}
