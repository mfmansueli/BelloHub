//
//  VaultAIPreferencesStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D216: the assistant's preferences are kept only in her vault, one per account. Two stores over one vault stand for
/// two iPhones once iCloud brought the change.
@MainActor
@Suite("VaultAIPreferencesStore")
struct VaultAIPreferencesStoreTests {
    @Test("Nothing in the vault means the defaults")
    func defaults() async {
        let store = VaultAIPreferencesStore(vault: VaultService(repository: InMemoryClientRecordRepository()))
        #expect(await store.load() == AIPreferences())
    }

    @Test("A vault that is not open reads the defaults and a save changes nothing")
    func noVault() async {
        let store = VaultAIPreferencesStore(vault: VaultService(repository: nil))
        store.save(AIPreferences(voiceEnabled: false))
        await store.settle()
        #expect(await store.load() == AIPreferences())
    }

    @Test("A switch turned off on one iPhone is off on the other, and on the screen there")
    func sharedBetweenIPhones() async {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let first = VaultAIPreferencesStore(vault: vault)
        let changed = AIPreferences(voiceEnabled: false, aiEnabled: true, deleteRecordingsAfterOrganizing: false)
        first.save(changed)
        await first.settle()

        let second = VaultAIPreferencesStore(vault: vault)
        #expect(await second.load() == changed)
        let model = AISettingsViewModel(store: second, voice: FakeVoiceCapture(), locale: Locale(identifier: "en"))
        await model.loadAsync()
        #expect(!model.voiceEnabled && !model.deleteRecordings)
    }
}
