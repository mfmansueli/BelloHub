//
//  BookingAttentionAlerts.swift
//  BelloHub
//

import Foundation

/// What Alerts says about her link visits that need her (the "Needs your attention" section): moves the booking site
/// refused (CALENDAR-APPOINTMENTS-07). Pure: built from what `BookingSyncService` keeps.
struct BookingAttentionAlerts: Equatable, Sendable {
    struct RefusedMove: Identifiable, Equatable, Sendable {
        /// The visit's id.
        let id: UUID
        let clientName: String
        let attemptedStart: Date
        let reason: LinkMoveRefusal.Reason
    }

    let refusedMoves: [RefusedMove]

    var isEmpty: Bool { refusedMoves.isEmpty }

    static let empty = BookingAttentionAlerts(refusedMoves: [])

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
