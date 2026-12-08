//
//  AppStores.swift
//  BelloHub
//

import Foundation

/// Where the session's services keep what they hold on this iPhone: the defaults suite (the UI-test suite in a test
/// launch, R2-02) and the app's one copy of her notification choices, which her vault fills (D216). Built once in
/// `AppDependencies`, so every service reads the same copy the settings write.
@MainActor
struct AppStores {
    let defaults: UserDefaults
    let notificationPrefs: InMemoryNotificationPrefsStore

    init(defaults: UserDefaults, notificationPrefs: InMemoryNotificationPrefsStore = InMemoryNotificationPrefsStore()) {
        self.defaults = defaults
        self.notificationPrefs = notificationPrefs
    }
}
