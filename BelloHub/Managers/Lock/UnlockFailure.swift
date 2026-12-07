//
//  UnlockFailure.swift
//  BelloHub
//

/// Why the Locked screen could not open the app.
enum UnlockFailure: Equatable, Sendable {
    /// Face or passcode did not match.
    case notRecognized
    /// She passed the check but this phone has no key for her records (iCloud Keychain off on a new phone).
    case keyMissing
    /// This phone has a key, but not the one her records were sealed with: it opens none of her clients (a key made
    /// here before the right one arrived from her other iPhone).
    case keyMismatch

    /// The key itself is the problem: the Locked screen says where it comes from, and Unlock reads the Keychain again.
    var needsKey: Bool { self == .keyMissing || self == .keyMismatch }
}
