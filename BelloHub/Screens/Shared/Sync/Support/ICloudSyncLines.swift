//
//  ICloudSyncLines.swift
//  BelloHub
//

/// What she reads about the vault's iCloud sync (D102, docs/13 flow 19). Pure: Privacy and security shows one line for
/// every status under "In your iCloud"; Home says only that iCloud is full, the one state that stops her new changes
/// from leaving this iPhone without her doing anything. Signed out of iCloud is said in Privacy only: some
/// professionals keep iCloud off on purpose, and a line on Home every day would nag (owner rule, D63: no warning in the
/// everyday path that adds worry).
enum ICloudSyncLines {
    /// The catalog key of the "In your iCloud" line of Privacy and security.
    static func privacyKey(_ status: SyncStatus) -> String {
        switch status {
        case .synced: "privacy.icloud.status.synced"
        case .syncing: "privacy.icloud.status.syncing"
        case .offline: "privacy.icloud.status.offline"
        case .iCloudUnavailable: "privacy.icloud.status.signedOut"
        case .iCloudFull: "privacy.icloud.status.full"
        case .error: "privacy.icloud.status.error"
        case .localOnly: "privacy.icloud.status.off"
        }
    }

    /// Whether Home shows the iCloud-full line.
    static func showsHomeNotice(_ status: SyncStatus) -> Bool {
        status == .iCloudFull
    }
}
