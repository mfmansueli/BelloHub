//
//  BookingSyncService+RefusedMoves.swift
//  BelloHub
//

import Foundation

/// A move of a link visit that the server refused (a time somebody booked online first): the visit goes back to the
/// server's time on the next sync, and the refusal stays on it, on its screen and in Alerts, until she chooses another
/// time or keeps this one (CALENDAR-APPOINTMENTS-07, CROSS-SYSTEM-04). Never a silent revert.
extension BookingSyncService {
    /// The queue dropped her move of `bookingID` to `attemptedStart` with `failure`.
    func didRefuseMove(bookingID: String, attemptedStart: Date, failure: BookingRepositoryError) {
        ledger.noteChange(of: bookingID)
        guard let reason = Self.refusalReason(for: failure) else {
            syncNow()
            return
        }
        let refusal = LinkMoveRefusal(attemptedStart: attemptedStart, reason: reason, refusedAt: now())
        Task {
            try? await appointments.markMoveRefused(bookingID: bookingID, refusal: refusal)
            await refreshRefusedMoves()
            syncNow()
        }
    }

    /// What she is told about a refused move; nil when there is no server to refuse it (a build without one).
    static func refusalReason(for failure: BookingRepositoryError) -> LinkMoveRefusal.Reason? {
        switch failure {
        case .conflict: .timeTaken
        case .notPublishedYet: nil
        default: .refused
        }
    }

    /// Reads the refused moves again from the vault (after a sync, a refusal, or her answer).
    func refreshRefusedMoves() async {
        guard let moves = try? await appointments.refusedMoves() else { return }
        refusedMoves = moves
    }

    /// She keeps the visit at the time the booking site holds: the refusal leaves the visit and Alerts.
    func keepCurrentTime(appointmentID: UUID) async {
        try? await appointments.dismissMoveRefusal(id: appointmentID)
        await refreshRefusedMoves()
    }
}
