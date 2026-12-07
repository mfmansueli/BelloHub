//
//  ServedPage.swift
//  BelloHub
//

import Foundation

/// What her public page serves now (`getPublicPage`): whether it takes bookings, and the form key clients seal to.
struct ServedPage: Equatable, Sendable {
    let inboxKey: InboxPublicKey?
    let acceptingBookings: Bool
    let pausedUntil: Date?
}
