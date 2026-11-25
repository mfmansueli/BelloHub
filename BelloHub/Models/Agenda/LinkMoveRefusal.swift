//
//  LinkMoveRefusal.swift
//  BelloHub
//

import Foundation

/// The booking site refused a move she made to a link visit, so the visit went back to the server's time
/// (CALENDAR-APPOINTMENTS-07): kept on the visit until she chooses another time or keeps the current one, so a refusal
/// is never a silent revert after she may already have told the client.
struct LinkMoveRefusal: Codable, Hashable, Sendable {
    enum Reason: String, Codable, Hashable, Sendable {
        /// Somebody booked that time online first (the server's CONFLICT).
        case timeTaken
        /// The server did not accept the move for another reason.
        case refused
    }

    /// The time she tried to move the visit to.
    let attemptedStart: Date
    let reason: Reason
    let refusedAt: Date
}
