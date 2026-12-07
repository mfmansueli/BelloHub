//
//  SnapshotTurn.swift
//  BelloHubTests
//

/// One component sweep draws at a time. Every drawing runs on the main actor, so sweeps side by side never finish
/// sooner; they only take turns, and every other main-actor test then waited behind a step of each of them for each of
/// its own steps. In the ship run of 2026-12-07 about 45 sweeps ran together: a policy test's seven queued saves, a
/// form draft's autosave and the StoreKit purchases each needed a few main-actor steps and were still unfinished
/// after a minute. With one sweep at a time (first come, first served) a step of another test waits at most one
/// drawing, and the sweeps take the same main-actor time in all.
@MainActor
enum SnapshotTurn {
    private static var isTaken = false
    private static var waiting: [CheckedContinuation<Void, Never>] = []

    /// Waits until no other sweep draws, then holds the turn until `give()`.
    static func take() async {
        guard isTaken else {
            isTaken = true
            return
        }
        await withCheckedContinuation { waiting.append($0) }
    }

    /// Hands the turn to the sweep that has waited longest, or frees it.
    static func give() {
        if waiting.isEmpty {
            isTaken = false
        } else {
            waiting.removeFirst().resume()
        }
    }
}
