//
//  CloudKitAccountMonitor.swift
//  BelloHub
//

import CloudKit

/// Whether this iPhone has an iCloud account the vault can sync with, and when that changes (signed in or out in
/// Settings, iCloud Drive turned off for the app). The mirroring only says so on its next failed step, so the status
/// would read "Syncing" for ever on an iPhone with no account; this answers at launch.
struct CloudKitAccountMonitor: ICloudAccountSource {
    let containerID: String

    func state() async -> ICloudAccountState {
        guard let status = try? await CKContainer(identifier: containerID).accountStatus() else { return .unknown }
        return Self.map(status)
    }

    func changes() -> AsyncStream<Void> {
        AsyncStream { continuation in
            let task = Task {
                for await _ in NotificationCenter.default.notifications(named: .CKAccountChanged) {
                    continuation.yield()
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    static func map(_ status: CKAccountStatus) -> ICloudAccountState {
        switch status {
        case .available: .available
        case .noAccount: .noAccount
        case .restricted: .restricted
        case .temporarilyUnavailable: .temporarilyUnavailable
        case .couldNotDetermine: .unknown
        @unknown default: .unknown
        }
    }
}
