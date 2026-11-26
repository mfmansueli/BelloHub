//
//  TaskToastScheduler.swift
//  BelloHub
//

import Foundation

/// The live timers: one main-actor task per scheduled piece of work, cancelled with its token.
@MainActor
final class TaskToastScheduler: ToastScheduling {
    private var tasks: [UUID: Task<Void, Never>] = [:]

    func schedule(after seconds: Double, _ work: @escaping @MainActor () -> Void) -> UUID {
        let token = UUID()
        tasks[token] = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            self?.tasks[token] = nil
            work()
        }
        return token
    }

    func cancel(_ token: UUID) {
        tasks.removeValue(forKey: token)?.cancel()
    }
}
