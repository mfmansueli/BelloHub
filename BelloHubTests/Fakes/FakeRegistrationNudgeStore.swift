//
//  FakeRegistrationNudgeStore.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// Home's registration-card dismissals in memory, readable by the test.
final class FakeRegistrationNudgeStore: RegistrationNudgeStoring, Sendable {
    private let state: OSAllocatedUnfairLock<[RegistrationNudge.Dismissal]>

    init(stored: [RegistrationNudge.Dismissal] = []) {
        state = OSAllocatedUnfairLock(initialState: stored)
    }

    var stored: [RegistrationNudge.Dismissal] { state.withLock { $0 } }

    func load() -> [RegistrationNudge.Dismissal] {
        stored
    }

    func save(_ dismissals: [RegistrationNudge.Dismissal]) {
        state.withLock { $0 = dismissals }
    }
}
