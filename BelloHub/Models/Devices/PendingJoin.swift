//
//  PendingJoin.swift
//  BelloHub
//

import Foundation

/// Her device's half of a request it joined (D348): its own value `rO` and the commitment it read **before** joining.
/// The reveal is checked against this copy, never against one read again.
struct PendingJoin: Codable, Equatable, Sendable {
    let requestId: String
    let approverNonce: Data
    let commitment: Data
    let joinedAt: Date
}
