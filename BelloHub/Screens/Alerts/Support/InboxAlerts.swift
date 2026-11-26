//
//  InboxAlerts.swift
//  BelloHub
//

import Foundation

/// The server part of the Alerts tab (2.4): booking and reschedule requests waiting for her answer, oldest first, the
/// times she suggested that are still held for a client (HOME-05), and the waitlist when somebody is on it. A request
/// she already answered leaves the list at once, before the server confirms. Pure; it takes `now`.
struct InboxAlerts: Equatable, Sendable {
    /// A time she suggested instead of a request: held for the client until it expires.
    struct Suggestion: Identifiable, Equatable, Sendable {
        /// The declined request's booking id.
        let id: String
        let clientName: String
        let startsAt: Date
        let expiresAt: Date
    }

    let bookingRequests: [IncomingBooking]
    let reschedules: [RescheduleRequest]
    var suggestions: [Suggestion] = []
    /// People still waiting or offered a time.
    let waitingCount: Int
    /// A cancelled time is free again: the waitlist card says so.
    let hasOpenTime: Bool
    /// People waiting whose days an open time fits and who were not offered yet (Home's "Today" row, HOME-08).
    var canTakeOpenTime = 0

    var isEmpty: Bool {
        bookingRequests.isEmpty && reschedules.isEmpty && suggestions.isEmpty && waitingCount == 0
    }

    /// HOME-09: with exactly one request waiting, the screen that answers it, so "Booking requests" opens it instead
    /// of the Alerts list.
    var singleRequestRoute: AgendaRoute? {
        switch (bookingRequests.count, reschedules.count) {
        case (1, 0): .bookingRequest(id: bookingRequests[0].id)
        case (0, 1): .rescheduleRequest(id: reschedules[0].id)
        default: nil
        }
    }

    static let empty = InboxAlerts(bookingRequests: [], reschedules: [], waitingCount: 0, hasOpenTime: false)

    static func make(snapshot: InboxSnapshot, answering: Set<String>, timeZone: TimeZone, now: Date) -> InboxAlerts {
        let board = WaitlistBoard.make(snapshot: snapshot, timeZone: timeZone, now: now)
        let suggestions = snapshot.liveSuggestions(now: now).map { held in
            Suggestion(
                id: held.targetID, clientName: snapshot.booking(id: held.targetID)?.client.name ?? "",
                startsAt: held.startsAt, expiresAt: held.expiresAt
            )
        }
        return InboxAlerts(
            bookingRequests: snapshot.pendingRequests.filter { !answering.contains($0.id) },
            reschedules: snapshot.pendingReschedules.filter { !answering.contains($0.id) },
            suggestions: suggestions,
            waitingCount: board.forThatDay.count + board.others.count,
            hasOpenTime: board.openTime != nil && !board.offerable.isEmpty,
            canTakeOpenTime: board.offerable.count
        )
    }
}
