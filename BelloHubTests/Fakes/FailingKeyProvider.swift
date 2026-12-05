//
//  FailingKeyProvider.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import os

/// A vault key that stops working after a number of uses, so a test can make a write fail half-way.
final class FailingKeyProvider: VaultKeyProviding {
    private let key = SymmetricKey(size: .bits256)
    private let remaining = OSAllocatedUnfairLock<Int?>(initialState: nil)

    /// Fails after `uses` more uses; nil works again.
    func fail(after uses: Int?) {
        remaining.withLock { $0 = uses }
    }

    func vaultKey() throws -> SymmetricKey {
        let works = remaining.withLock { left in
            guard let count = left else { return true }
            left = max(count - 1, 0)
            return count > 0
        }
        guard works else { throw VaultError.locked }
        return key
    }
}
