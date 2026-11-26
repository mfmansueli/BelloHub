//
//  UITestDiagnosticsStore.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The problem reports of a UI test launch: in memory, empty, or one sample crash report with `-uiDiagnostics`, so
/// Help > Send problem reports can be checked without waiting a day for MetricKit. DEBUG only.
@MainActor
final class UITestDiagnosticsStore: DiagnosticsStoring {
    private var reports: [DiagnosticReport]

    init(sample: Bool) {
        let json = Data(#"{"crashDiagnostics":[{"diagnosticMetaData":{"appVersion":"1.0","exceptionType":1}}]}"#.utf8)
        reports = sample ? [DiagnosticReport(rawPayload: json, receivedAt: .now)].compactMap(\.self) : []
    }

    func load() -> [DiagnosticReport] { reports }

    func save(_ reports: [DiagnosticReport]) throws { self.reports = reports }
}
#endif
