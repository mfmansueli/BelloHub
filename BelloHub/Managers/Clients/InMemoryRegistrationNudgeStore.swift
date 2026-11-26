//
//  InMemoryRegistrationNudgeStore.swift
//  BelloHub
//

import Foundation
import os

/// Home's card dismissals for as long as the process lives: previews and tests that build a
/// `ClientRegistrationService` without a store. The app passes `DefaultsRegistrationNudgeStore` with the session's
/// defaults (the UI-test suite in a test launch), so nothing an earlier launch put away leaks into the next one.
final class InMemoryRegistrationNudgeStore: RegistrationNudgeStoring, Sendable {
    private let state: OSAllocatedUnfairLock<[RegistrationNudge.Dismissal]>

    init(stored: [RegistrationNudge.Dismissal] = []) {
        state = OSAllocatedUnfairLock(initialState: stored)
    }

    func load() -> [RegistrationNudge.Dismissal] {
        state.withLock { $0 }
    }

    func save(_ dismissals: [RegistrationNudge.Dismissal]) {
        state.withLock { $0 = dismissals }
    }
}
