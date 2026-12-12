//
//  KeychainDeviceSecretStore.swift
//  BelloHub
//

import Foundation
import Security

/// `DeviceSecretStoring` in the Keychain: generic passwords of service `app.bellohub.device`, this device only and
/// not synchronizable. The id is readable after the first unlock (push registration runs in the background); the
/// join records only while the iPhone is unlocked (security checklist 2).
struct KeychainDeviceSecretStore: DeviceSecretStoring {
    enum Failure: Error, Equatable {
        case unexpectedStatus(OSStatus)
    }

    var service = "app.bellohub.device"

    func deviceID() throws -> String {
        if let data = try read(account: "deviceId"), let text = String(data: data, encoding: .utf8),
           UUID(uuidString: text) != nil {
            return text
        }
        let made = UUID().uuidString.lowercased()
        try write(Data(made.utf8), account: "deviceId", accessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly)
        return made
    }

    func resetDeviceID() throws {
        try delete(account: "deviceId")
    }

    func pendingJoins() throws -> [PendingJoin] {
        guard let data = try read(account: "joins") else { return [] }
        return (try? JSONDecoder().decode([PendingJoin].self, from: data)) ?? []
    }

    func savePendingJoins(_ joins: [PendingJoin]) throws {
        guard !joins.isEmpty else { return try delete(account: "joins") }
        try write(
            try JSONEncoder().encode(joins), account: "joins", accessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        )
    }

    // MARK: - Keychain

    private func query(_ account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: false,
            kSecUseDataProtectionKeychain as String: true
        ]
    }

    private func read(account: String) throws -> Data? {
        var request = query(account)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        switch status {
        case errSecSuccess: return result as? Data
        case errSecItemNotFound: return nil
        default: throw Failure.unexpectedStatus(status)
        }
    }

    private func write(_ data: Data, account: String, accessible: CFString) throws {
        var attributes = query(account)
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = accessible
        let status = SecItemAdd(attributes as CFDictionary, nil)
        if status == errSecDuplicateItem {
            let update = SecItemUpdate(query(account) as CFDictionary, [kSecValueData as String: data] as CFDictionary)
            guard update == errSecSuccess else { throw Failure.unexpectedStatus(update) }
        } else if status != errSecSuccess {
            throw Failure.unexpectedStatus(status)
        }
    }

    private func delete(account: String) throws {
        let status = SecItemDelete(query(account) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw Failure.unexpectedStatus(status) }
    }
}
