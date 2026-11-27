//
//  SyncStatus.swift
//  BelloHub
//

import Foundation

/// Where the vault's iCloud sync stands (D102): the "In your iCloud" line of Privacy and security and, when iCloud is
/// full, the line on Home (`ICloudSyncLines`, docs/13 flow 19).
enum SyncStatus: Equatable, Sendable {
    /// Sync is not on: the store opened on this iPhone only (`VaultService.live`'s fallback). Records stay on this
    /// iPhone and in its backup.
    case localOnly
    /// Everything is up to date as of this moment, if known.
    case synced(Date?)
    case syncing
    /// No network. Changes are saved on the phone and sync when it is back.
    case offline
    /// Not signed in to iCloud, iCloud is off for the app, or the account needs her password again.
    case iCloudUnavailable
    /// The professional's iCloud storage is full; photos are the usual cause (docs/02-DECISIONS.md, risk 3).
    case iCloudFull
    case error

    /// Whether the vault is set to sync with an iCloud account that is there (it may be offline, full or failing).
    var syncsWithAccount: Bool {
        self != .localOnly && self != .iCloudUnavailable
    }
}
