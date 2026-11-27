//
//  SyncNotice.swift
//  BelloHub
//

/// The one quiet line Home and Calendar show when what she did has not reached the server yet (CROSS-SYSTEM-13,
/// HOME-INBOX-15): offline, changes waiting to be sent, or her booking page not up to date. Nil when all is sent.
/// Pure: built from the outbound queue's state and the publishing state. (The vault's iCloud sync is not this: it is
/// `SyncStatusService`, read through `ICloudSyncLines`.)
enum SyncNotice: Equatable, Sendable {
    /// The phone cannot reach the server; whatever she does waits and goes out when it can.
    case offline
    /// The server is busy; changes wait in the queue and are retried.
    case waiting
    /// Her booking page did not take her latest changes (refused, or nothing bookable on a live page).
    case pageOutOfDate

    static func make(queueWaitingOn: BookingRepositoryError?, pendingCount: Int, publish: PublishState) -> SyncNotice? {
        if queueWaitingOn == .unreachable { return .offline }
        if case .error(.offline, _) = publish { return .offline }
        if queueWaitingOn != nil && pendingCount > 0 { return .waiting }
        switch publish {
        case .error(let failure, wasOnline: true) where !failure.isRetryable:
            return .pageOutOfDate
        case .blocked:
            return .pageOutOfDate
        default:
            return nil
        }
    }
}
