//
//  KeyManager+Import.swift
//  BelloHub
//

import Foundation

/// A seed that arrived from her other device (an envelope, K5) or from her recovery key (K14). It goes into memory as a
/// candidate first, so the vault can be asked whether it opens her records; only then is it saved (security
/// checklist 7). Nothing here decides whether it is hers: `DeviceApprovalService` does.
extension KeyManager {
    /// The seed this iPhone holds, for sealing it to a new device or saving it as the recovery key.
    func currentSeed() throws -> Data {
        guard let seed = try store.loadSeed() else { throw VaultError.noSeed }
        return seed
    }

    /// The account fingerprint of the seed this iPhone holds (D346); nil when it has none.
    func currentSeedFingerprint() throws -> String? {
        try store.loadSeed().map(SeedFingerprint.of)
    }

    /// Installs `seed` in memory only, for a check of the records it opens.
    func installCandidate(_ seed: Data) {
        holder.install(entropy: seed)
        status = .unlocked
    }

    /// Keeps the candidate in memory: saved to iCloud Keychain, which carries it to her other devices too.
    func keepCandidate(_ seed: Data) throws {
        try store.saveSeed(seed)
        try loadInboxGeneration()
    }

    /// The candidate was not hers: memory is cleared and this iPhone still has no key.
    func dropCandidate() {
        holder.clear()
        status = .needsRestore
    }
}
