//
//  KeychainSubscriptionSnapshotStore.swift
//  BelloHub
//

import Foundation
import os
import Security

/// The last proven plan state (`SubscriptionSnapshot`, JSON, D59) in the Keychain: a generic password with service
/// `app.bellohub.subscription` and account `snapshot.v1`. `AfterFirstUnlockThisDeviceOnly` and never synchronised,
/// so it is not in an iTunes or Finder backup someone could edit to read "active" (SEC-33), not in iCloud Keychain, and
/// does not move to a new iPhone. It holds a kind, a period, a signed end and a time, nothing personal; an unreadable
/// item reads as none, and errors are logged by status code only.
struct KeychainSubscriptionSnapshotStore: SubscriptionSnapshotStoring {
    var service = "app.bellohub.subscription"
    var account = "snapshot.v1"
    private let logger = Logger(subsystem: "app.bellohub", category: "store")

    func load() -> SubscriptionSnapshot? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        switch status {
        case errSecSuccess:
            guard let data = result as? Data,
                  let snapshot = try? JSONDecoder().decode(SubscriptionSnapshot.self, from: data) else {
                logger.error("plan snapshot unreadable")
                return nil
            }
            return snapshot
        case errSecItemNotFound:
            return nil
        default:
            logger.error("plan snapshot read failed status=\(status, privacy: .public)")
            return nil
        }
    }

    func save(_ snapshot: SubscriptionSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        var attributes = baseQuery()
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(attributes as CFDictionary, nil)
        if status == errSecDuplicateItem {
            let update = SecItemUpdate(baseQuery() as CFDictionary, [kSecValueData as String: data] as CFDictionary)
            if update != errSecSuccess {
                logger.error("plan snapshot update failed status=\(update, privacy: .public)")
            }
        } else if status != errSecSuccess {
            logger.error("plan snapshot save failed status=\(status, privacy: .public)")
        }
    }

    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: false,
            kSecUseDataProtectionKeychain as String: true
        ]
    }
}
