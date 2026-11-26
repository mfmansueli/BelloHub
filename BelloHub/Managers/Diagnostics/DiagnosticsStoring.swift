//
//  DiagnosticsStoring.swift
//  BelloHub
//

import Foundation

/// Where the kept problem reports live on this iPhone: a file (`FileDiagnosticsStore`), memory in UI tests and fakes
/// in unit tests.
@MainActor
protocol DiagnosticsStoring {
    func load() -> [DiagnosticReport]
    func save(_ reports: [DiagnosticReport]) throws
}
