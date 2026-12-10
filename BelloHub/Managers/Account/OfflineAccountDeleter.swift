//
//  OfflineAccountDeleter.swift
//  BelloHub
//

#if DEBUG
/// No server: only this iPhone is cleared and the done screen says so. DEBUG only, for UI-test launches (no network),
/// `-devLogin` runs (whose token the server rightly refuses) and previews; the app uses `RemoteAccountDeleter`.
/// A UI test can say how many online visits the server would cancel (`-uiUpcomingBookings 2`) and how many devices are
/// signed in (`-uiSignedInDevices 2`).
struct OfflineAccountDeleter: AccountDeleting {
    var upcomingBookings = 0
    var signedInDevices: Int?

    func deleteAccount(_ request: AccountDeletionRequest) async throws -> AccountDeletionOutcome {
        .deviceOnly
    }

    func deletionPreview() async throws -> AccountDeletionPreview {
        AccountDeletionPreview(upcomingBookings: upcomingBookings, signedInDevices: signedInDevices)
    }
}
#endif
