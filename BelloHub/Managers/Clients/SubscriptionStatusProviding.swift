//
//  SubscriptionStatusProviding.swift
//  BelloHub
//

/// Whether she has a paid plan, as this iPhone proves it from Apple's signed data (D59: nothing about a purchase goes
/// to our server). `SubscriptionService` in the app; `UnsubscribedStatus` and fakes elsewhere.
@MainActor
protocol SubscriptionStatusProviding: AnyObject {
    var hasActivePlan: Bool { get }
    /// False only in the first instant of a launch, before the last proven state or the store was read. The gate never
    /// treats "not known yet" as "no plan" where that would hold back a paying professional (D61).
    var knowsPlan: Bool { get }
}

extension SubscriptionStatusProviding {
    var knowsPlan: Bool { true }
}
