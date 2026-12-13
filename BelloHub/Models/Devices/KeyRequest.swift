//
//  KeyRequest.swift
//  BelloHub
//

import Foundation

/// A new device asking for her vault key, as her other device reads it (`getKeyRequests`, API.md 6.9). Everything
/// here comes from the server, so nothing is trusted: the model is only shown, and the key and value are checked
/// against the commitment her device kept when it joined.
struct KeyRequest: Decodable, Equatable, Identifiable, Sendable {
    /// How the asking device signed in, from its ID token on the server (never typed by the asker).
    enum SignIn: String, Decodable, Sendable {
        case apple = "apple.com"
        case phone
        case other

        init(from decoder: any Decoder) throws {
            self = Self(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .other
        }
    }

    let requestId: String
    let deviceId: String
    /// An Apple model identifier ("iPhone16,1"); shown through `DeviceModelName`.
    let model: String
    let signedInWith: SignIn
    let commitment: String
    let joinedBy: String?
    /// Once revealed.
    let publicKey: String?
    let nonce: String?
    let createdAt: Date
    let expiresAt: Date

    var id: String { requestId }
    var isRevealed: Bool { publicKey != nil && nonce != nil }
}
