//
//  OfflineAccountDeleter+LaunchOptions.swift
//  BelloHub
//

#if DEBUG
extension OfflineAccountDeleter {
    /// The server a UI test describes: the online visits a deletion would cancel (`-uiUpcomingBookings`) and the
    /// devices signed in to the account (`-uiSignedInDevices`, L3).
    init(options: LaunchOptions) {
        self.init(upcomingBookings: options.uiUpcomingBookings ?? 0, signedInDevices: options.uiSignedInDevices)
    }
}
#endif
