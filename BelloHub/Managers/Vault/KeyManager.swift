//
//  KeyManager.swift
//  BelloHub
//

import CryptoKit
import Foundation
import Observation
import Security

/// Owns the seed and the derived keys of the signed-in professional. The seed is created on first use, kept in
/// iCloud Keychain through `KeyStoring`, and turned into keys held in memory only while the app is unlocked. This type
/// never prompts: Face ID is the app lock's (S3).
@MainActor
@Observable
final class KeyManager {
    enum Status: Equatable {
        /// Not looked at yet.
        case unknown
        /// This device has no seed: a new phone whose iCloud Keychain has not brought it (yet). Her other device
        /// approves this one (K4), or her recovery key opens it (K14).
        case needsRestore
        case locked
        case unlocked
    }

    var status: Status = .unknown
    /// The inbox key generation her booking page publishes (docs/06 section 4.3). Observed, so the form key Privacy
    /// shows changes the moment she replaces it. Not a secret: it only says which derived key is current.
    private(set) var inboxGeneration = KeyRotationPlan.firstGeneration
    let store: any KeyStoring
    let holder: VaultKeyHolder

    /// What the repository's codec reads keys from.
    var keyProvider: any VaultKeyProviding { holder }

    init(store: any KeyStoring = KeychainKeyStore(), holder: VaultKeyHolder = VaultKeyHolder()) {
        self.store = store
        self.holder = holder
    }

    // MARK: - Lifecycle

    /// Before the first sensitive write: reads the seed, creating one if the device has never had one **and**
    /// this is a first launch (`createIfMissing`). A device that lost its seed must restore, not silently start a
    /// new vault, or her old records would become unreadable.
    func prepare(createIfMissing: Bool) throws {
        if let seed = try store.loadSeed() {
            try loadInboxGeneration()
            holder.install(entropy: seed)
            status = .unlocked
        } else if createIfMissing {
            let seed = try Self.randomEntropy()
            try store.saveSeed(seed)
            try loadInboxGeneration()
            holder.install(entropy: seed)
            status = .unlocked
        } else {
            status = .needsRestore
        }
    }

    /// Clears every key from memory (app lock, background grace period over).
    func lock() {
        holder.clear()
        if status == .unlocked { status = .locked }
    }

    func unlock() throws {
        guard let seed = try store.loadSeed() else {
            status = .needsRestore
            throw VaultError.noSeed
        }
        try loadInboxGeneration()
        holder.install(entropy: seed)
        status = .unlocked
    }

    /// A short hash of the vault key in memory (nil while locked), to remember which key she chose to go on with
    /// (D201). The hash cannot give the key back.
    var vaultKeyFingerprint: String? {
        guard let key = try? holder.vaultKey() else { return nil }
        let digest = key.withUnsafeBytes { SHA256.hash(data: Data($0)) }
        return digest.prefix(16).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Inbox key pair (sealed mailbox)

    /// The X25519 key pair of a generation, for opening envelopes. Only `MailboxService` should call this.
    func inboxPrivateKey(generation: Int = 1) throws -> Curve25519.KeyAgreement.PrivateKey {
        try KeyDerivation.inboxPrivateKey(rootKey: holder.rootKey(), generation: generation)
    }

    /// Makes `generation` the one her page publishes, after the server took its key (`PublishingService`).
    func adoptInboxGeneration(_ generation: Int) throws {
        let plan = KeyRotationPlan(currentGeneration: generation)
        try store.saveInboxGeneration(plan.currentGeneration)
        inboxGeneration = plan.currentGeneration
    }

    /// The stored generation, or the first one when she never replaced her key. A Keychain that does not answer fails
    /// the unlock like the seed would: guessing generation 1 would publish a key the server may have closed.
    func loadInboxGeneration() throws {
        inboxGeneration = KeyRotationPlan(
            currentGeneration: try store.loadInboxGeneration() ?? KeyRotationPlan.firstGeneration
        ).currentGeneration
    }

    private static func randomEntropy() throws -> Data {
        var bytes = [UInt8](repeating: 0, count: KeyDerivation.entropyLength)
        guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else {
            throw VaultError.entropyUnavailable
        }
        return Data(bytes)
    }
}
