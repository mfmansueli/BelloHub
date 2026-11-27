//
//  KeychainSubscriptionSnapshotStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Security
import Testing

/// SEC-33: the last proven plan state lives in the simulator's real Keychain, this device only and never synchronised,
/// so an edited backup cannot set it. Each test uses its own service name and deletes its item.
@Suite("KeychainSubscriptionSnapshotStore")
struct KeychainSubscriptionSnapshotStoreTests {
    private let active = SubscriptionSnapshot(
        state: .active(period: .yearly, expiresAt: TestClock.days(30), willRenew: true), seenAt: TestClock.now
    )

    @Test("Nothing is stored at first; a saved snapshot reads back, and saving again replaces it")
    func saveLoadReplace() {
        let store = makeStore()
        defer { delete(store) }

        #expect(store.load() == nil)
        store.save(active)
        #expect(store.load() == active)

        let later = active.seen(at: TestClock.days(2))
        store.save(later)
        #expect(store.load() == later)
    }

    @Test("The item is readable only on this iPhone after the first unlock, and never synchronised")
    func thisDeviceOnly() throws {
        let store = makeStore()
        defer { delete(store) }
        store.save(active)

        var query = baseQuery(store)
        query[kSecReturnAttributes as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        #expect(SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess)
        let attributes = try #require(result as? [String: Any])

        #expect(attributes[kSecAttrAccessible as String] as? String
            == kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String)
        #expect((attributes[kSecAttrSynchronizable as String] as? Bool) != true)
    }

    @Test("An item that is not a snapshot reads as none")
    func unreadableItem() {
        let store = makeStore()
        defer { delete(store) }
        var attributes = baseQuery(store)
        attributes[kSecValueData as String] = Data("not json".utf8)
        #expect(SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess)

        #expect(store.load() == nil)
    }

    // MARK: - Helpers

    private func makeStore() -> KeychainSubscriptionSnapshotStore {
        KeychainSubscriptionSnapshotStore(service: "app.bellohub.tests.\(UUID().uuidString)", account: "snapshot.v1")
    }

    private func baseQuery(_ store: KeychainSubscriptionSnapshotStore) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: store.service,
            kSecAttrAccount as String: store.account,
            kSecUseDataProtectionKeychain as String: true
        ]
    }

    private func delete(_ store: KeychainSubscriptionSnapshotStore) {
        SecItemDelete(baseQuery(store) as CFDictionary)
    }
}
