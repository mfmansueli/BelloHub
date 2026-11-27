//
//  SyncedZoneErasing.swift
//  BelloHub
//

/// Deletes the vault's synced zone from the private CloudKit database (account deletion, `VaultWipeScope`):
/// CloudKit in the app (`CloudKitZoneEraser`), a fake in tests.
protocol SyncedZoneErasing: Sendable {
    func eraseSyncedZone(containerID: String) async throws
}
