//
//  SyncNotice.swift
//  BelloHub
//

/// The one quiet line Home and Calendar show when what she did has not reached the server yet (CROSS-SYSTEM-13,
/// HOME-INBOX-15): offline, changes waiting to be sent, or her booking page not up to date. Nil when all is sent.
/// Offline and waiting are status lines (offline is normal for her app and goes away by itself); the page out of date
/// is an action line that opens Booking page, where the card says what to fix (D125).
/// Pure: built from the outbound queue's state and the publishing state. (The vault's iCloud sync is not this: it is
/// `SyncStatusService`, read through `ICloudSyncLines`.)
enum SyncNotice: Hashable, Sendable {
    /// The phone cannot reach the server; whatever she does waits and goes out when it can.
    case offline
    /// The server is busy; changes wait in the queue and are retried.
    case waiting
    /// Her booking page did not take her latest changes (refused, or nothing bookable on a live page).
    case pageOutOfDate

    /// Where it stands among the notices of a place (D125).
    var level: NoticeLevel {
        switch self {
        case .offline, .waiting: .status
        case .pageOutOfDate: .action
        }
    }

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
