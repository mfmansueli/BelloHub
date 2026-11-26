//
//  DiagnosticsExport.swift
//  BelloHub
//

import Foundation

/// The file she shares from Help > Send problem reports (LP-04): one JSON object with a format number and the kept
/// reports, newest first, each with the day it arrived and MetricKit's own (sanitized) payload. Readable by a person
/// and by Xcode's tooling; nothing else is added (no account, no device id, no client data). Pure and tested.
enum DiagnosticsExport {
    static let fileName = "BelloHub-problem-reports.json"
    static let format = 1

    /// Nil when there is nothing to send.
    static func data(for reports: [DiagnosticReport]) -> Data? {
        guard !reports.isEmpty else { return nil }
        let formatter = ISO8601DateFormatter()
        let entries: [[String: Any]] = reports.compactMap { report in
            guard let payload = try? JSONSerialization.jsonObject(with: report.payload) else { return nil }
            return ["receivedAt": formatter.string(from: report.receivedAt), "payload": payload]
        }
        let root: [String: Any] = ["format": format, "reports": entries]
        return try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])
    }
}
