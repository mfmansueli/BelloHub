//
//  RegistrationUsage.swift
//  BelloHub
//

import Foundation

/// How many of the free client registrations she has used (D42), for the "x of 10 used" counter. A snapshot of
/// `RegistrationQuota` in the words a screen needs.
struct RegistrationUsage: Equatable, Sendable {
    let used: Int
    let limit: Int
    /// With a plan registrations are unlimited: the counter and the limit message are hidden.
    let isUnlimited: Bool
    /// False only for `unknown`, before the ledger was read. A count that was read is known even at 0, so a new
    /// account is told it has all 10 free registrations (Plan's ring, 2026-11-29) instead of being shown nothing, and
    /// `unknown` never equals a read zero.
    let isKnown: Bool

    init(quota: RegistrationQuota) {
        self.init(quota: quota, isKnown: true)
    }

    private init(quota: RegistrationQuota, isKnown: Bool) {
        used = quota.used
        limit = RegistrationQuota.freeLimit
        isUnlimited = quota.hasActivePlan
        self.isKnown = isKnown
    }

    /// Nothing known yet (the first instant, before the ledger was read).
    static let unknown = RegistrationUsage(
        quota: RegistrationQuota(ledgerCount: 0, hasActivePlan: false), isKnown: false
    )

    var remainingFree: Int { max(limit - used, 0) }
    var isFreeAllowanceUsed: Bool { used >= limit }
}
