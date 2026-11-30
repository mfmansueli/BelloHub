//
//  VaultFormResponseCounts.swift
//  BelloHub
//

import Foundation

/// The library's answer counts (`FormResponseCounting`, FORMS-A) read from the answers kept in the vault (FORMS-B),
/// every version and client together. The repository is looked up on each read, because the vault can be locked or
/// reopened while the session lasts.
struct VaultFormResponseCounts: FormResponseCounting {
    let vault: VaultService

    func responseCounts() async throws -> [UUID: Int] {
        guard let repository = await vault.repository else { return [:] }
        return try await repository.formResponseCounts()
    }
}
