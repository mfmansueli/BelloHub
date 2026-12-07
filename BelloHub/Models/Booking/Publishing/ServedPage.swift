//
//  ServedPage.swift
//  BelloHub
//

import Foundation

/// Her public page as the server serves it now (`getPublicPage`): its address, whether it takes bookings, the form key
/// clients seal to, and when it was last published, from whichever of her devices (D205).
struct ServedPage: Equatable, Sendable {
    /// The address the page lives at; an old address of hers leads here, so it can differ from the one asked for.
    let slug: String
    let inboxKey: InboxPublicKey?
    let acceptingBookings: Bool
    let pausedUntil: Date?
    /// The server's time of the last publish; nil from a server that does not say.
    let updatedAt: Date?
}
