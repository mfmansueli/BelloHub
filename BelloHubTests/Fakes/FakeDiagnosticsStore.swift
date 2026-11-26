//
//  FakeDiagnosticsStore.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Problem reports in memory, with a switch that makes saving fail.
@MainActor
final class FakeDiagnosticsStore: DiagnosticsStoring {
    struct SaveFailed: Error {}

    private(set) var saved: [[DiagnosticReport]] = []
    private var stored: [DiagnosticReport]
    var failsToSave = false

    init(stored: [DiagnosticReport] = []) {
        self.stored = stored
    }

    func load() -> [DiagnosticReport] { stored }

    func save(_ reports: [DiagnosticReport]) throws {
        if failsToSave { throw SaveFailed() }
        stored = reports
        saved.append(reports)
    }
}
