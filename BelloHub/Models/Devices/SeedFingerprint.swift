//
//  SeedFingerprint.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The account's seed fingerprint (plan option A, D346): SHA-256 of a tag and the seed, as 64 lower-case hex
/// characters. The server keeps it so no device starts a second key by mistake; it cannot give the seed back. The tag
/// keeps it apart from every other hash of the seed (D201's `vaultKeyFingerprint` hashes a derived key instead).
enum SeedFingerprint {
    private static let tag = Data("BelloHub seed fingerprint v1".utf8)

    static func of(_ seed: Data) -> String {
        SHA256.hash(data: tag + seed).map { String(format: "%02x", $0) }.joined()
    }

    /// Whether `seed` is the one behind `fingerprint`, compared in constant time.
    static func matches(_ seed: Data, fingerprint: String) -> Bool {
        ConstantTime.equal(of(seed), fingerprint.lowercased())
    }
}
