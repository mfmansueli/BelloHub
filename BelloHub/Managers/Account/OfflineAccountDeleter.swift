//
//  OfflineAccountDeleter.swift
//  BelloHub
//

#if DEBUG
/// No server: only this iPhone is cleared and the done screen says so. DEBUG only, for UI-test launches (no network),
/// `-devLogin` runs (whose token the server rightly refuses) and previews; the app uses `RemoteAccountDeleter`.
/// A UI test can say how many online visits the server would cancel (`-uiUpcomingBookings 2`).
struct OfflineAccountDeleter: AccountDeleting {
    var upcomingBookings = 0

    func deleteAccount(_ request: AccountDeletionRequest) async throws -> AccountDeletionOutcome {
        .deviceOnly
    }

    func upcomingBookingsToCancel() async throws -> Int {
        upcomingBookings
    }
}
#endif
