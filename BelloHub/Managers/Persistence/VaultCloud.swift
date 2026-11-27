//
//  VaultCloud.swift
//  BelloHub
//

/// Where the vault syncs (D2, D102): her private CloudKit database in the app's container. The identifier must match
/// `com.apple.developer.icloud-container-identifiers` in `SupportFiles/BelloHub.entitlements` (one file for Debug and
/// Release; `scripts/check-project-settings.sh` checks it), and `zoneName` is the zone SwiftData's CloudKit
/// mirroring writes into.
enum VaultCloud {
    static let containerID = "iCloud.com.bellohub"
    /// The record zone `NSPersistentCloudKitContainer` (under SwiftData) creates in the private database. Deleting it
    /// removes every synced record at once (account deletion, `wipeEverything`).
    static let zoneName = "com.apple.coredata.cloudkit.zone"
}
