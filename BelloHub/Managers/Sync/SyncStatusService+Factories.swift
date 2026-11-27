//
//  SyncStatusService+Factories.swift
//  BelloHub
//

import Foundation

extension SyncStatusService {
    /// CloudKit's own events and the iCloud account when the vault syncs; a fixed "not syncing" when it opened on this
    /// iPhone only (D102).
    static func live(vault: VaultService) -> SyncStatusService {
        guard vault.syncsWithICloud else { return SyncStatusService(source: NoSyncEvents(), initial: .localOnly) }
        return SyncStatusService(
            source: CloudKitSyncMonitor(), account: CloudKitAccountMonitor(containerID: VaultCloud.containerID),
            initial: .syncing
        )
    }

    #if DEBUG
    /// `-uiSync full` and the others fix the iCloud status of a UI-test launch (docs/13 flow 19); with none it is up
    /// to date, so no screen shows an iCloud line it was not asked for.
    static func forUITests(named name: String?) -> SyncStatusService {
        let status: SyncStatus = switch name {
        case "syncing": .syncing
        case "offline": .offline
        case "signedOut": .iCloudUnavailable
        case "full": .iCloudFull
        case "error": .error
        case "off": .localOnly
        default: .synced(nil)
        }
        return SyncStatusService(source: NoSyncEvents(), initial: status)
    }
    #endif
}
