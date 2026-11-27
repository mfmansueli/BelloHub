//
//  ICloudAccountSource.swift
//  BelloHub
//

/// The iCloud account behind the vault's sync: CloudKit in the app (`CloudKitAccountMonitor`), a fake in tests.
protocol ICloudAccountSource: Sendable {
    /// The account as it is now.
    func state() async -> ICloudAccountState
    /// One value each time the account changes; read `state()` again then.
    func changes() -> AsyncStream<Void>
}
