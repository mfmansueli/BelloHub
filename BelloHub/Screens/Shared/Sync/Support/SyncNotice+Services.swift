//
//  SyncNotice+Services.swift
//  BelloHub
//

extension SyncNotice {
    /// The notice for the inbox's queue and the publisher right now; nil without them (previews) or when all is sent.
    @MainActor
    static func current(inbox: BookingSyncService?, publishing: PublishingService?) -> SyncNotice? {
        make(
            queueWaitingOn: inbox?.queue.waitingOn, pendingCount: inbox?.queue.pending.count ?? 0,
            publish: publishing?.state ?? .notOnline
        )
    }
}
