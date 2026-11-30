//
//  BookingPageNotice.swift
//  BelloHub
//

import Foundation

/// One notice the booking page settings can show in their top slot (D125). The case names the notice only; the screen
/// reads the words from the state it already has (the ViewModel's messages, the publishing state).
enum BookingPageNotice: Hashable, Identifiable, Sendable {
    /// The page is online but takes no bookings (no service switched on).
    case publishBlocked
    /// The last publish failed.
    case publishFailure
    /// A change did not save.
    case saveError
    /// The settings could not be read.
    case loadError

    var id: Self { self }
}
