//
//  KeyEnvelope.swift
//  BelloHub
//

import Foundation

/// Her vault seed sealed to the asking device's temporary key (API.md 6.9, `KeyEnvelope`). The server relays it and
/// cannot open it; only the device that asked holds the private key.
struct KeyEnvelope: Codable, Equatable, Sendable {
    static let currentVersion = 1
    static let suiteName = "hpke-x25519-hkdf-sha256-chacha20poly1305"

    let version: Int
    let suite: String
    /// base64url, the 32-byte encapsulated key.
    let enc: String
    /// base64url, the sealed seed and its 16-byte tag.
    let ct: String

    private enum CodingKeys: String, CodingKey {
        case version = "v"
        case suite, enc, ct
    }

    init(enc: String, ct: String) {
        version = Self.currentVersion
        suite = Self.suiteName
        self.enc = enc
        self.ct = ct
    }
}
