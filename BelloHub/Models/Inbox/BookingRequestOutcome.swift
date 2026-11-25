//
//  BookingRequestOutcome.swift
//  BelloHub
//

/// What the server answers to `respondBookingRequest` (API.md 6.3).
enum BookingRequestOutcome: String, Codable, Equatable, Sendable {
    case confirmed
    case declined
    /// Kept only so an older server's answer still reads: since D59/D61 the server never refuses an approval for the
    /// plan (the app opens the paywall before it sends one). The booking stays pending.
    case needsSubscription
}
