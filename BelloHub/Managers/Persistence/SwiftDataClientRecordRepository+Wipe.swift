//
//  SwiftDataClientRecordRepository+Wipe.swift
//  BelloHub
//

import Foundation
import os
import SwiftData

extension SwiftDataClientRecordRepository {
    /// Every `VaultItem` goes, whatever its kind, in one commit. Photos stored in external storage are deleted with
    /// their items by SwiftData. Each item is deleted on its own (not a batch delete) so CloudKit mirroring records
    /// every deletion and the iCloud copy empties too (D102). Deleting her account also deletes the synced zone, so
    /// nothing is left in iCloud even if the app is removed before the deletions are sent (`VaultWipeScope`).
    func wipeEverything(_ scope: VaultWipeScope) async throws {
        for item in try modelContext.fetch(FetchDescriptor<VaultItem>()) {
            modelContext.delete(item)
        }
        try commit()
        changes.notify()
        if scope == .accountDeleted { await deleteSyncedZone() }
    }

    /// Best effort: offline, or with no iCloud account, the item deletions above go out when CloudKit can send them,
    /// and the seed leaves her iCloud Keychain with the account (`AccountService`), so what is left cannot be opened.
    /// The local wipe never waits on iCloud to succeed.
    private func deleteSyncedZone() async {
        guard let cloudKitContainerID else { return }
        do {
            try await zoneEraser.eraseSyncedZone(containerID: cloudKitContainerID)
        } catch {
            logger.error("synced zone not deleted: \(String(describing: type(of: error)), privacy: .public)")
        }
    }
}
