//
//  InMemoryNotificationPrefsStore.swift
//  BelloHub
//

import Foundation
import os

/// Notification prefs for as long as the process lives: previews and tests that build a screen without the session's
/// `NotificationSettingsService`. The app hands every screen that service's store (the session's defaults: the
/// UI-test suite in a test launch), so a switch one test run turned off never leaks into the next (R2-02).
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
