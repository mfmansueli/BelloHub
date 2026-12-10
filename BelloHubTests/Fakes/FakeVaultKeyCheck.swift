//
//  FakeVaultKeyCheck.swift
//  BelloHubTests
//

@testable import BelloHub

/// A key check a test scripts: whether the key in memory opens her records, and how many times it was asked.
@MainActor
final class FakeVaultKeyCheck: VaultKeyChecking {
    var opens: Bool
    private(set) var checks = 0
    private(set) var accepted = 0

    init(opens: Bool) {
        self.opens = opens
    }

    func keyOpensVault() async -> Bool {
        checks += 1
        return opens || accepted > 0
    }

    func acceptCurrentKey() {
        accepted += 1
    }
}
