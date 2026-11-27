//
//  SubscriptionSnapshotStoring.swift
//  BelloHub
//

import Foundation

/// Where the last proven plan state is kept on this iPhone (`SubscriptionSnapshot`, D59). The app keeps it in the
/// Keychain, this device only (`KeychainSubscriptionSnapshotStore`, SEC-33); tests use an in-memory fake.
protocol SubscriptionSnapshotStoring: Sendable {
    func load() -> SubscriptionSnapshot?
    func save(_ snapshot: SubscriptionSnapshot)
}
