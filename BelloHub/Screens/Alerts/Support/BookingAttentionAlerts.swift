//
//  BookingAttentionAlerts.swift
//  BelloHub
//

import Foundation

/// What Alerts says about her link visits that need her (the "Needs your attention" section): moves the booking site
/// refused (CALENDAR-APPOINTMENTS-07) and online bookings that overlap a visit she added by hand (HOME-INBOX-07).
/// Pure: built from what `BookingSyncService` keeps.
struct BookingAttentionAlerts: Equatable, Sendable {
    struct RefusedMove: Identifiable, Equatable, Sendable {
        /// The visit's id.
        let id: UUID
        let clientName: String
        let attemptedStart: Date
        let reason: LinkMoveRefusal.Reason
    }

    /// An online booking at the same time as a visit she added by hand.
    struct Overlap: Identifiable, Equatable, Sendable {
        /// The conflict's id (booking and visit).
        let id: String
        let clientName: String
        let startsAt: Date
        /// The visit she added by hand, which she can move.
        let appointmentID: UUID
    }

    let refusedMoves: [RefusedMove]
    var overlaps: [Overlap] = []

    var isEmpty: Bool { refusedMoves.isEmpty && overlaps.isEmpty }
    var count: Int { refusedMoves.count + overlaps.count }

    static let empty = BookingAttentionAlerts(refusedMoves: [])

    /// The same, with the overlaps the last sync found; a conflict whose booking is no longer known is left out.
    func adding(conflicts: [BookingConflict], snapshot: InboxSnapshot) -> BookingAttentionAlerts {
        var copy = self
        copy.overlaps = conflicts.compactMap { conflict in
            guard let booking = snapshot.booking(id: conflict.bookingID) else { return nil }
            return Overlap(
                id: conflict.id, clientName: booking.client.name, startsAt: booking.startsAt,
                appointmentID: conflict.appointmentID
            )
        }
        return copy
    }

    /// Only visits that still hold time and still carry a refusal, soonest first.
    static func make(refusedMoves visits: [Appointment], clientNames: [UUID: String]) -> BookingAttentionAlerts {
        let moves = visits
            .filter { $0.status.holdsTime }
            .sorted { $0.startsAt < $1.startsAt }
            .compactMap { visit -> RefusedMove? in
                guard let refusal = visit.moveRefusal else { return nil }
                return RefusedMove(
                    id: visit.id, clientName: clientNames[visit.clientID] ?? "", attemptedStart: refusal.attemptedStart,
                    reason: refusal.reason
                )
            }
        return BookingAttentionAlerts(refusedMoves: moves)
    }
}
