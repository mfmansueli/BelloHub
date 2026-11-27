//
//  HeldOffer.swift
//  BelloHub
//

import Foundation

/// A time the server holds for one person behind a one-time key (HOME-05): a waitlist offer (2.9) or a suggested time
/// for a declined request (2.10). The server keeps only the key's hash, so this copy is the only way to send the link
/// again; it lives in the inbox snapshot (per user, removed on sign-out) until the hold expires. Booking facts only.
struct HeldOffer: Hashable, Codable, Sendable {
    enum Kind: String, Codable, Sendable {
        /// `offerWaitlistSlot`: `targetID` is the waitlist entry.
        case waitlist
        /// `suggestBookingTime`: `targetID` is the booking request it declined.
        case suggestion
    }

    let kind: Kind
    let targetID: String
    let holdKey: String
    let startsAt: Date
    /// When the server lets the time go.
    let expiresAt: Date
    let serviceName: String

    /// The link still books the time.
    func isLive(now: Date) -> Bool { expiresAt > now }

    /// The link the person opens: `<web>/<slug>/time?offer=<holdKey>` (API.md 5.4).
    func url(link: BookingLink) -> URL {
        BookingSuggestionOutcome.offerURL(link: link, holdKey: holdKey)
    }
}
