//
//  Gate.swift
//  BelloHubTests
//

/// Holds an async step until the test opens it, so a test can look at what is true while the step is still running
/// (a sign-out's farewell call, a slow server answer). Opening twice, or before anyone waits, is fine.
@MainActor
final class Gate {
    private var isOpen = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    /// Whether someone is waiting at the gate right now.
    var hasWaiter: Bool { !waiting.isEmpty }

    func wait() async {
        guard !isOpen else { return }
        await withCheckedContinuation { waiting.append($0) }
    }

    func open() {
        isOpen = true
        waiting.forEach { $0.resume() }
        waiting = []
    }
}
