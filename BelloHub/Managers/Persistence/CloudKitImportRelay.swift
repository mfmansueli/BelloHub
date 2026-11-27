//
//  CloudKitImportRelay.swift
//  BelloHub
//

import CoreData

/// Her other iPhone's changes reach the store through CloudKit's import, which runs outside the repository, so no
/// `commit()` announces them. When an import ends, the relay tells the vault's broadcaster, and every list that streams
/// from the vault loads again (D102). The only other file that reads the CloudKit mirroring notifications is
/// `CloudKitSyncMonitor`, for the status.
enum CloudKitImportRelay {
    static func start(notifying changes: VaultChangeBroadcaster) -> Task<Void, Never> {
        Task {
            let name = NSPersistentCloudKitContainer.eventChangedNotification
            for await notification in NotificationCenter.default.notifications(named: name) {
                let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
                    as? NSPersistentCloudKitContainer.Event
                guard let event, Self.announces(type: event.type, finished: event.endDate != nil,
                                                succeeded: event.succeeded) else { continue }
                changes.notify()
            }
        }
    }

    /// Only a finished, successful import brings anything new; setup and export events change nothing she reads.
    static func announces(type: NSPersistentCloudKitContainer.EventType, finished: Bool, succeeded: Bool) -> Bool {
        type == .import && finished && succeeded
    }
}
