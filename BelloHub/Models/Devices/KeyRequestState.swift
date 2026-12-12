//
//  KeyRequestState.swift
//  BelloHub
//

import Foundation

/// The asking device's view of its own request (`getKeyRequest`, API.md 6.9).
struct KeyRequestState: Decodable, Equatable, Sendable {
    enum Status: String, Decodable, Sendable {
        case pending
        case approved
        case refused
        case expired
    }

    let status: Status
    let expiresAt: Date
    /// Her device's value, once it joined; the number needs it.
    let approverNonce: String?
    /// With `approved` only.
    let envelope: KeyEnvelope?
}
