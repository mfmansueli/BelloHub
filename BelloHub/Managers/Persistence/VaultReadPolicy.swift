//
//  VaultReadPolicy.swift
//  BelloHub
//

import os

/// How the repository treats a kind whose every stored item fails to open. By default that fails the read: a vault
/// sealed with another key must never look empty. Once she chose to go on with this iPhone's key (D201, "Continue
/// without them"), those items are left out instead, so her lists, the agenda's booking import and new clients work
/// while the old records stay in the vault, sealed. Set by `VaultKeyCheckService` before the app opens. A handle class
/// (CLAUDE.md section 2, concurrency) because the repository's actor reads it.
final class VaultReadPolicy: Sendable {
    private let skips = OSAllocatedUnfairLock(initialState: false)

    init() {}

    var skipsUnreadable: Bool {
        get { skips.withLock { $0 } }
        set { skips.withLock { $0 = newValue } }
    }
}
