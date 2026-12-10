//
//  VaultWriteActivity.swift
//  BelloHub
//

import UIKit

/// Keeps the app awake while a write she started is on its way to the vault, so leaving the app right after a tap
/// never cuts it (2026-12-07: a message given up on one iPhone never reached the store, and her other iPhone offered
/// it again). One background task for all writes in flight: it begins with the first and ends with the last. The
/// shared lists (`SharedValueList`) begin it at the tap; leaving the app (`VaultService.keepPendingWritesAlive`)
/// begins it until every write already asked of the repository has committed.
@MainActor
final class VaultWriteActivity {
    /// Pure infrastructure: one background task for the whole app (CLAUDE.md section 2, singletons).
    static let shared = VaultWriteActivity()

    private var inFlight = 0
    private var task: UIBackgroundTaskIdentifier = .invalid

    /// A write starts: the app keeps running in the background until `end()`.
    func begin() {
        inFlight += 1
        guard task == .invalid else { return }
        task = UIApplication.shared.beginBackgroundTask(withName: "vault.write") { [weak self] in
            MainActor.assumeIsolated { self?.expire() }
        }
    }

    /// A write committed (or failed and said so).
    func end() {
        inFlight = max(0, inFlight - 1)
        if inFlight == 0 { finish() }
    }

    /// Runs `work` inside `begin()` / `end()`.
    func run<T>(_ work: () async throws -> T) async rethrows -> T {
        begin()
        defer { end() }
        return try await work()
    }

    /// Writes still on their way (tests).
    var isActive: Bool { inFlight > 0 }

    // MARK: - Private

    /// The system's time is up: end the task so the app is not killed for holding it.
    private func expire() {
        inFlight = 0
        finish()
    }

    private func finish() {
        guard task != .invalid else { return }
        UIApplication.shared.endBackgroundTask(task)
        task = .invalid
    }
}
