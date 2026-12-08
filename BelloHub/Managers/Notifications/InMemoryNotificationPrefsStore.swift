//
//  InMemoryNotificationPrefsStore.swift
//  BelloHub
//

import Foundation
import os

/// Notification prefs for as long as the process lives. Her vault is their only copy (D216): the app makes one of
/// these (`AppDependencies`), `NotificationSettingsService` fills it from the vault, and the scheduler, the mailbox,
/// the publisher and every screen read it. Previews and tests that build a screen without the session get their own.
final class InMemoryNotificationPrefsStore: NotificationPrefsStoring, Sendable {
    private let state: OSAllocatedUnfairLock<NotificationPrefs>

    init(stored: NotificationPrefs = .standard) {
        state = OSAllocatedUnfairLock(initialState: stored)
    }

    func load() -> NotificationPrefs {
        state.withLock { $0 }
    }

    func save(_ prefs: NotificationPrefs) throws {
        state.withLock { $0 = prefs }
    }
}
