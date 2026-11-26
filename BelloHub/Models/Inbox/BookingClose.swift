//
//  BookingClose.swift
//  BelloHub
//

import Foundation

/// JOURNEY-04: her close of a visit that came from her link, as `closeBookingByOwner` takes it (API.md section 6.3):
/// the booking id and what she decided, nothing else. The server stores only the booking's status from it, never what
/// was done in the visit, a note or anything from the client's record (docs/06). Kept in the outbound queue, so it is
/// `Codable`; a no-show's count still goes by phone through `markNoShow`.
struct BookingClose: Hashable, Codable, Sendable {
    /// What she decided. The raw values are the server's `outcome` words.
    enum Outcome: String, Hashable, Codable, Sendable, CaseIterable {
        /// Mark completed, or a close in Visits to close: the visit took place.
        case completed
        /// The client did not come.
        case noShow
        /// Her undo of a close right after it: the booking is confirmed again.
        case reopened
    }

    /// The booking's status after the call, as the server answers it.
    enum Status: String, Decodable, Sendable {
        case completed
        case noShow
        case confirmed
    }

    /// The server's answer.
    struct Answer: Decodable, Equatable, Sendable {
        let status: Status
    }

    let bookingId: String
    let outcome: Outcome
}
