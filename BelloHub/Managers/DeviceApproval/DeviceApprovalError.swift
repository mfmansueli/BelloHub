//
//  DeviceApprovalError.swift
//  BelloHub
//

import Foundation

/// What a key-request or device call can end in (API.md 6.9 and 6.6), in the words the screens act on.
enum DeviceApprovalError: Error, Equatable, Sendable {
    /// This device was removed from her account (`DEVICE_REMOVED`): sign out and drop the local copy only.
    case deviceRemoved
    /// This device's key is not the account's (`SEED_MISMATCH`): wait for hers; seal and publish nothing.
    case seedMismatch
    /// A key change needs a sign-in of the last 5 minutes (`RECENT_SIGN_IN_REQUIRED`, D347).
    case recentSignInRequired
    /// The revealed key and value do not match the commitment (`KEY_MISMATCH`, or her own check).
    case keyMismatch
    /// Another device already joined or answered (`ALREADY_ANSWERED`).
    case alreadyAnswered
    /// Not ready yet (`CONFLICT`: reveal before the join, approve before the reveal).
    case notReady
    /// The request's 10 minutes are over, or it is gone (`TOKEN_EXPIRED`, `NOT_FOUND`).
    case expired
    case rateLimited(retryAfterSeconds: Int?)
    case network
    /// Anything else the server said; never shown as text.
    case server

    /// The server's codes that `CallableErrorMapper` leaves as `unexpected` (API.md 6.9).
    private static let codes: [String: DeviceApprovalError] = [
        "DEVICE_REMOVED": .deviceRemoved, "SEED_MISMATCH": .seedMismatch,
        "RECENT_SIGN_IN_REQUIRED": .recentSignInRequired, "KEY_MISMATCH": .keyMismatch,
        "ALREADY_ANSWERED": .alreadyAnswered
    ]

    static func from(_ error: any Error) -> DeviceApprovalError {
        if let known = error as? DeviceApprovalError { return known }
        guard let server = error as? ServerError else { return .server }
        switch server {
        case .unexpected(let code): return codes[code] ?? .server
        case .conflict: return .notReady
        case .notFound: return .expired
        case .rateLimited(let seconds): return .rateLimited(retryAfterSeconds: seconds)
        case .network, .unavailable: return .network
        default: return .server
        }
    }
}
