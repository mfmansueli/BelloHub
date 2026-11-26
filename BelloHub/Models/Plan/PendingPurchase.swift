//
//  PendingPurchase.swift
//  BelloHub
//

import Foundation

/// A purchase Apple is asking someone about first (Ask to Buy, her bank's check): StoreKit answers `.pending` and
/// the plan arrives later through its updates. The Plan screen and the paywall keep saying so until the plan comes or
/// the request is too old to wait for (Apple lets a purchase request expire after a day). Pure.
enum PendingPurchase {
    static let lifetime: TimeInterval = 24 * 3600

    static func isWaiting(since: Date?, now: Date, state: SubscriptionState) -> Bool {
        guard let since, !state.hasActivePlan else { return false }
        return now.timeIntervalSince(since) < lifetime
    }
}
