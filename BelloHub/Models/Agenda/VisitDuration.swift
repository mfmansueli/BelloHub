//
//  VisitDuration.swift
//  BelloHub
//

import Foundation

/// How long a visit takes, the one rule for it in the app (D19, D183): the service's own minutes, or the sum of the
/// options chosen when it has options, then each guest in sequence with the same service and options, then the
/// add-ons once. The server's `totalMinutes` in `functions/src/lib/rules.ts` and the page's `totals` in
/// `web/src/app/booking/summary.ts` give the same answers: the shared rules fixture (firebase/scripts/rules-fixtures)
/// fails a server test when they drift.
enum VisitDuration {
    /// No visit may take more than this (the server's `MAX_TOTAL_MINUTES`).
    static let maximumMinutes = 12 * 60

    /// The minutes of one person's service: the chosen options added up, or the service's own minutes without any.
    static func serviceMinutes(serviceMinutes: Int, optionMinutes: [Int] = []) -> Int {
        optionMinutes.isEmpty ? max(serviceMinutes, 0) : optionMinutes.reduce(0) { $0 + max($1, 0) }
    }

    static func totalMinutes(serviceMinutes: Int, optionMinutes: [Int] = [], addOnMinutes: [Int], guests: Int) -> Int {
        let base = Self.serviceMinutes(serviceMinutes: serviceMinutes, optionMinutes: optionMinutes)
        return base + addOnMinutes.reduce(0) { $0 + max($1, 0) } + max(guests, 0) * base
    }

    /// The shortest visit a service can be booked as (D56 part 3, "Keep my day compact"): its shortest option, or its
    /// own minutes without options.
    static func shortestMinutes(serviceMinutes: Int, optionMinutes: [Int] = []) -> Int {
        optionMinutes.map { max($0, 0) }.min() ?? max(serviceMinutes, 0)
    }

    static func exceedsMaximum(_ totalMinutes: Int) -> Bool {
        totalMinutes > maximumMinutes
    }
}
