//
//  DiagnosticsRetention.swift
//  BelloHub
//

import Foundation

/// Which problem reports stay on the iPhone (LP-04): at most `maxReports`, none older than `maxAge`, newest first, each
/// payload once. Enough for support to see a pattern, small enough never to matter for storage. Pure and tested.
enum DiagnosticsRetention {
    static let maxReports = 20
    static let maxAge: TimeInterval = 30 * 24 * 60 * 60

    /// `existing` plus `new`, deduplicated by id (the first time a payload arrived wins), without reports older than
    /// `maxAge` at `now`, newest first, capped at `maxReports`.
    static func kept(_ existing: [DiagnosticReport], adding new: [DiagnosticReport], now: Date) -> [DiagnosticReport] {
        var byID: [String: DiagnosticReport] = [:]
        for report in existing + new where byID[report.id].map({ report.receivedAt < $0.receivedAt }) ?? true {
            byID[report.id] = report
        }
        let oldest = now.addingTimeInterval(-maxAge)
        return byID.values
            .filter { $0.receivedAt >= oldest }
            .sorted { ($0.receivedAt, $0.id) > ($1.receivedAt, $1.id) }
            .prefix(maxReports)
            .map(\.self)
    }
}
