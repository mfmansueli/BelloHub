//
//  CloudKitSyncMonitor.swift
//  BelloHub
//

import CloudKit
import CoreData

/// Turns the CloudKit mirroring notifications (`NSPersistentCloudKitContainer.eventChangedNotification`, which
/// SwiftData posts too) into `SyncEvent`s. The only file that knows the CloudKit error codes.
struct CloudKitSyncMonitor: SyncEventSource {
    func events() -> AsyncStream<SyncEvent> {
        AsyncStream { continuation in
            let task = Task {
                let name = NSPersistentCloudKitContainer.eventChangedNotification
                for await notification in NotificationCenter.default.notifications(named: name) {
                    let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
                        as? NSPersistentCloudKitContainer.Event
                    guard let event else { continue }
                    continuation.yield(Self.map(finishedAt: event.endDate, error: event.error))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    static func map(finishedAt endDate: Date?, error: (any Error)?) -> SyncEvent {
        SyncEvent(isFinished: endDate != nil, failure: error.map(failure(for:)), date: endDate ?? Date())
    }

    /// The mirroring often reports a `CKError` inside an `NSError` (`NSUnderlyingErrorKey`), and a full iCloud or a
    /// signed-out account inside a `.partialFailure` (one error per record): both are looked through, so a full iCloud
    /// is never shown as a generic failure.
    static func failure(for error: any Error) -> SyncFailure {
        guard let cloudError = cloudKitError(in: error) else { return .other }
        if cloudError.code == .partialFailure {
            let parts = (cloudError.partialErrorsByItemID ?? [:]).values.map { failure(for: $0) }
            return [SyncFailure.quotaExceeded, .notSignedIn, .networkUnavailable].first(where: parts.contains) ?? .other
        }
        switch cloudError.code {
        case .notAuthenticated, .accountTemporarilyUnavailable, .managedAccountRestricted:
            return .notSignedIn
        case .quotaExceeded:
            return .quotaExceeded
        case .networkUnavailable, .networkFailure:
            return .networkUnavailable
        default:
            return .other
        }
    }

    private static func cloudKitError(in error: any Error) -> CKError? {
        if let cloudError = error as? CKError { return cloudError }
        return ((error as NSError).userInfo[NSUnderlyingErrorKey] as? any Error).flatMap(cloudKitError(in:))
    }
}
