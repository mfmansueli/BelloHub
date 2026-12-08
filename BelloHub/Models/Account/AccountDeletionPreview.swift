//
//  AccountDeletionPreview.swift
//  BelloHub
//

/// What deleting her account would reach, as the server counts it (`previewAccountDeletion`): the confirmed online
/// visits still to come it would cancel (ENTRY-04) and how many of her devices are signed in (L3, one per push token).
/// Counts only. `signedInDevices` is nil when the server did not say (one deployed before L3).
struct AccountDeletionPreview: Equatable, Sendable {
    var upcomingBookings: Int
    var signedInDevices: Int?
}
