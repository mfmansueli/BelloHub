//
//  ManualToastScheduler.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Toast timers that run only when a test says so: time moves by hand, never by sleeping.
@MainActor
final class ManualToastScheduler: ToastScheduling {
    struct Entry {
        let token: UUID
        let seconds: Double
        let work: @MainActor () -> Void
    }

    private(set) var pending: [Entry] = []

    /// The delays still waiting, oldest first.
    var pendingDelays: [Double] { pending.map(\.seconds) }

    func schedule(after seconds: Double, _ work: @escaping @MainActor () -> Void) -> UUID {
        let token = UUID()
        pending.append(Entry(token: token, seconds: seconds, work: work))
        return token
    }

    func cancel(_ token: UUID) {
        pending.removeAll { $0.token == token }
    }

    /// Runs the pending work scheduled with exactly this delay.
    func fire(after seconds: Double) {
        let due = pending.filter { $0.seconds == seconds }
        pending.removeAll { $0.seconds == seconds }
        due.forEach { $0.work() }
    }

    /// Runs everything pending, as if all the time passed.
    func fireAll() {
        let due = pending
        pending.removeAll()
        due.forEach { $0.work() }
    }
}
