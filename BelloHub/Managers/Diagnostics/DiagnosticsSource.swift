//
//  DiagnosticsSource.swift
//  BelloHub
//

import Foundation

/// Where problem reports come from: MetricKit on the iPhone (`MetricKitDiagnosticsSource`), a fake in the tests. Each
/// payload arrives as the system's JSON (`jsonRepresentation()`), so nothing past this protocol imports MetricKit.
@MainActor
protocol DiagnosticsSource: AnyObject {
    /// Starts listening; `receive` gets the payloads delivered since the last launch and every later delivery. Called
    /// once.
    func start(receive: @escaping @MainActor ([Data]) -> Void)
}
