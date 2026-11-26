//
//  DiagnosticsService.swift
//  BelloHub
//

import Foundation
import Observation
import os

/// The problem reports of this iPhone (LP-04): MetricKit's crash and hang diagnostics, sanitized
/// (`DiagnosticPayloadSanitizer`), kept on the device (`DiagnosticsRetention`) and shared only when she chooses to,
/// from Help > Send problem reports. Nothing is sent by the app itself, so the App Privacy answer for diagnostics stays
/// "not collected" (docs/store/app-privacy.md). A singleton because MetricKit must be listening from launch, before
/// any view exists (CLAUDE.md section 2); the view tree reads it through `.environment`.
@MainActor
@Observable
final class DiagnosticsService {
    static let shared = DiagnosticsService.forApp()

    /// Newest first.
    private(set) var reports: [DiagnosticReport] = []

    private let store: any DiagnosticsStoring
    private let source: (any DiagnosticsSource)?
    /// The clock for the arrival day and the 30-day window; fixed in tests.
    private let now: () -> Date
    private var started = false
    private let logger = Logger(subsystem: "app.bellohub", category: "diagnostics")

    init(store: any DiagnosticsStoring, source: (any DiagnosticsSource)?, now: @escaping () -> Date = Date.init) {
        self.store = store
        self.source = source
        self.now = now
    }

    // MARK: - API

    /// The file to share, or nil when there is nothing to send (the Help row is then hidden).
    var exportData: Data? { DiagnosticsExport.data(for: reports) }

    /// Loads the kept reports and starts listening. Idempotent.
    func start() {
        guard !started else { return }
        started = true
        reports = DiagnosticsRetention.kept(store.load(), adding: [], now: now())
        source?.start { [weak self] payloads in self?.receive(payloads) }
    }

    /// New payloads from the source: sanitized, merged, saved. A payload that is not a JSON object is dropped.
    func receive(_ payloads: [Data]) {
        let date = now()
        let new = payloads.compactMap { DiagnosticReport(rawPayload: $0, receivedAt: date) }
        guard !new.isEmpty else { return }
        let kept = DiagnosticsRetention.kept(reports, adding: new, now: date)
        guard kept != reports else { return }
        // Kept in memory even if the file cannot be written: the report is still worth sharing in this session.
        reports = kept
        do {
            try store.save(kept)
        } catch {
            logger.error("Problem reports not saved")
        }
        logger.info("Problem reports kept: \(kept.count, privacy: .public)")
    }

    // MARK: - Factory

    private static func forApp() -> DiagnosticsService {
        #if DEBUG
        let options = LaunchOptions.current
        if options.isUITesting {
            return DiagnosticsService(store: UITestDiagnosticsStore(sample: options.uiDiagnostics), source: nil)
        }
        #endif
        return DiagnosticsService(store: FileDiagnosticsStore(), source: MetricKitDiagnosticsSource())
    }
}
