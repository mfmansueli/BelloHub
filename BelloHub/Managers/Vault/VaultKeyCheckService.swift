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
/// Why it exists (owner's iPhone 15 Pro, 2026-12-07): the vault arrived from her iCloud (D102) sealed with the key of
/// her other iPhone, while this iPhone held a key of its own. The app opened anyway; her list could not be read and
/// the import failed with "check your iPhone's storage".
@MainActor
final class VaultKeyCheckService: VaultKeyChecking {
    private let vault: VaultService
    private let logger = Logger(subsystem: "app.bellohub", category: "vault")

    init(vault: VaultService) {
        self.vault = vault
    }

    func keyOpensVault() async -> Bool {
        guard let repository = vault.repository else { return true }
        do {
            _ = try await repository.allClients()
            return true
        } catch VaultRepositoryError.unreadable {
            logger.error("the key in memory opens none of the clients in the vault")
            return false
        } catch {
            return true
        }
    }
}
