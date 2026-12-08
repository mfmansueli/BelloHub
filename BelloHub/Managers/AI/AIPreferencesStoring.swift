//
//  AIPreferencesStoring.swift
//  BelloHub
//

import Foundation

/// Where the assistant's preferences are kept (her vault, `VaultAIPreferencesStore`). Its own protocol so a test
/// injects a fake.
@MainActor
protocol AIPreferencesStoring: AnyObject {
    /// The saved preferences, or the defaults when nothing was saved or what was saved cannot be read.
    func load() async -> AIPreferences
    func save(_ preferences: AIPreferences)
}
