//
//  CancellationEvaluator.swift
//  BelloHub
//

import Foundation

/// Applies a `CancellationPolicy` to one visit. The booking page evaluates the policy **as of the booking** (a snapshot
/// stored with it) so a later edit never changes a client's rights retroactively.
enum CancellationEvaluator {
    /// Whether a cancellation by the client at `cancelledAt` is late. A cancellation by the professional never is.
    static func isLateCancellation(policy: CancellationPolicy, startsAt: Date, cancelledAt: Date) -> Bool {
        startsAt.timeIntervalSince(cancelledAt) / 3600 < Double(policy.freeWindowHours)
    }
}
