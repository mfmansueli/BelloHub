//
//  VaultAIPreferencesStore.swift
//  BelloHub
//

import Foundation

/// Keeps `AIPreferences` in her vault, their only copy (D216): one value per account, so a switch she turns on one
/// iPhone is the same on her other one when the screen opens there. Nothing is kept on the device.
@MainActor
final class VaultAIPreferencesStore: AIPreferencesStoring {
    private static let key = "prefs"
    private let list: SharedValueList<AIPreferences>

    init(vault: VaultService, now: @escaping @Sendable () -> Date = { Date() }) {
        list = SharedValueList(namespace: "account.aiPreferences", vault: vault, now: now)
    }

    func load() async -> AIPreferences {
        await list.values()?[Self.key] ?? AIPreferences()
    }

    func save(_ preferences: AIPreferences) {
        list.set([Self.key: preferences])
    }

    /// Waits until her last change is in the vault (tests).
    func settle() async {
        await list.settle()
    }
}
