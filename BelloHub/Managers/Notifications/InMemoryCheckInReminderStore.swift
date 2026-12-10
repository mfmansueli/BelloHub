//
//  InMemoryCheckInReminderStore.swift
//  BelloHub
//

import Foundation
import os

/// The check-in reminders as the planner reads them. Her vault is their only copy (D216): `NotificationService`
/// fills this from it (`startSharing`) and writes every change to both, so a reminder set on one iPhone waits on all.
final class InMemoryCheckInReminderStore: CheckInReminderStoring, Sendable {
    private let state: OSAllocatedUnfairLock<[CheckInReminder]>

    init(stored: [CheckInReminder] = []) {
        state = OSAllocatedUnfairLock(initialState: stored)
    }

    func load() -> [CheckInReminder] {
        state.withLock { $0 }
    }

    func save(_ reminders: [CheckInReminder]) {
        state.withLock { $0 = reminders }
    }
}
