//
//  SyncStatusReducer.swift
//  BelloHub
//

/// How one `SyncEvent` changes the `SyncStatus`. Pure and table-tested.
enum SyncStatusReducer {
    static func reduce(_ current: SyncStatus, with event: SyncEvent) -> SyncStatus {
        if let failure = event.failure {
            return status(for: failure)
        }
        return event.isFinished ? .synced(event.date) : .syncing
    }

    /// The account read at launch and after each change. Signed out or restricted, nothing syncs whatever the last
    /// event said; back, the next sync step tells the rest, so it reads "Syncing" until then.
    static func reduce(_ current: SyncStatus, account: ICloudAccountState) -> SyncStatus {
        switch account {
        case .noAccount, .restricted, .temporarilyUnavailable:
            .iCloudUnavailable
        case .available:
            current == .iCloudUnavailable || current == .localOnly ? .syncing : current
        case .unknown:
            current
        }
    }

    static func status(for failure: SyncFailure) -> SyncStatus {
        switch failure {
        case .notSignedIn: .iCloudUnavailable
        case .quotaExceeded: .iCloudFull
        case .networkUnavailable: .offline
        case .other: .error
        }
    }
}
