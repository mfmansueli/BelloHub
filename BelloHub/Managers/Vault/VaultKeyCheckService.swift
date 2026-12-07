//
//  VaultKeyCheckService.swift
//  BelloHub
//

import Foundation
import os

/// The vault's answer to "does this key open her records?" (`VaultKeyChecking`), read through her clients: every
/// client has a sealed part, and the repository throws `VaultRepositoryError.unreadable` only when **every** one of
/// them fails to open, so one damaged record never reads as a wrong key.
///
/// Why it exists (owner's two iPhones on one Apple Account, 2026-12-07): the vault arrived from her iCloud (D102)
/// sealed with one key while the iPhone held another. The app opened anyway; her list could not be read, the import
/// failed with "check your iPhone's storage", and the booking page's visits never reached the agenda.
@MainActor
final class VaultKeyCheckService: VaultKeyChecking {
    private let vault: VaultService
    private let keys: KeyManager?
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: "app.bellohub", category: "vault")

    init(vault: VaultService, keys: KeyManager? = nil, defaults: UserDefaults = .standard) {
        self.vault = vault
        self.keys = keys
        self.defaults = defaults
    }

    func keyOpensVault() async -> Bool {
        let opens = await check()
        #if DEBUG
        VaultKeyDiagnostics.write(
            opens: opens, fingerprint: keys?.vaultKeyFingerprint,
            accepted: defaults.string(forKey: DefaultsKey.acceptedVaultKey),
            inboxKeyID: try? keys?.currentInboxPublicKey().keyId
        )
        #endif
        return opens
    }

    private func check() async -> Bool {
        guard let repository = vault.repository else { return true }
        let policy = (repository as? SwiftDataClientRecordRepository)?.readPolicy
        // Every check starts strict: a key restored from the 12 words is judged on its own.
        policy?.skipsUnreadable = false
        do {
            _ = try await repository.allClients()
            return true
        } catch VaultRepositoryError.unreadable {
            if let fingerprint = keys?.vaultKeyFingerprint,
               defaults.string(forKey: DefaultsKey.acceptedVaultKey) == fingerprint {
                policy?.skipsUnreadable = true
                return true
            }
            logger.error("the key in memory opens none of the clients in the vault")
            return false
        } catch {
            return true
        }
    }

    func acceptCurrentKey() {
        guard let fingerprint = keys?.vaultKeyFingerprint else { return }
        defaults.set(fingerprint, forKey: DefaultsKey.acceptedVaultKey)
        logger.notice("she chose to go on with the key in memory; records it cannot open stay sealed")
    }
}
