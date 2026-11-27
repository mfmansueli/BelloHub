//
//  CloudKitZoneEraser.swift
//  BelloHub
//

import CloudKit

/// Deletes `VaultCloud.zoneName` from her private database. The mirroring then finds the zone gone and starts an empty
/// one from the (already emptied) store.
struct CloudKitZoneEraser: SyncedZoneErasing {
    func eraseSyncedZone(containerID: String) async throws {
        let zone = CKRecordZone.ID(zoneName: VaultCloud.zoneName, ownerName: CKCurrentUserDefaultName)
        _ = try await CKContainer(identifier: containerID).privateCloudDatabase.deleteRecordZone(withID: zone)
    }
}
