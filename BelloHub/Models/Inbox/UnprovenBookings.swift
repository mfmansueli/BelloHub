//
//  UnprovenBookings.swift
//  BelloHub
//

import Foundation

/// D82 (SEC-05, the app half): a phone typed on the booking page is a hint, never an identity. A booking the server
/// marked `phoneUnproven` whose phone is the number of a client she already had goes into her calendar on that client
/// (the time is held either way), but it only looks like that client until she answers "Is this {client}?": until
/// then nothing from it is filed into the record by itself (a form or a check-in through its visit waits as "Looks
/// like", `MailboxClientMatcher`). "Somebody else" moves its visit to a new client from what was typed. Pure.
enum UnprovenBookings {
    struct Question: Identifiable, Equatable, Sendable {
        /// The booking id.
        let id: String
        let clientID: UUID
        let clientName: String
        /// The name typed on the page.
        let typedName: String
        let serviceName: String
        let startsAt: Date
    }

    /// The booking still waits for her to say whose it is.
    static func isUnconfirmed(_ booking: IncomingBooking?, answered: Set<String>) -> Bool {
        guard let booking else { return false }
        return booking.phoneUnproven && !answered.contains(booking.id)
    }

    /// One question per unanswered unproven booking in her calendar whose phone is a client she had before it, the
    /// client the importer put it on (the first with that number). A booking that made a new client asks nothing.
    /// Bookings that ended more than `lookBack` ago are let go. Soonest first.
    static func questions(
        bookings: [IncomingBooking], answered: Set<String>, clients: [Client], now: Date,
        lookBack: TimeInterval = 14 * 86_400
    ) -> [Question] {
        bookings
            .filter { isUnconfirmed($0, answered: answered) && inCalendar($0) && $0.endsAt > now - lookBack }
            .compactMap { booking -> Question? in
                // The importer's own comparison, so the question is about the client it really put the visit on.
                guard let phone = BookingImporter.normalized(booking.client.phone),
                      let client = clients.first(where: { BookingImporter.normalized($0.phoneE164) == phone }),
                      client.createdAt < booking.createdAt
                else { return nil }
                return Question(
                    id: booking.id, clientID: client.id, clientName: client.name, typedName: booking.client.name,
                    serviceName: booking.serviceName, startsAt: booking.startsAt
                )
            }
            .sorted { ($0.startsAt, $0.id) < ($1.startsAt, $1.id) }
    }

    /// The client "Somebody else" makes: what was typed on the page, as a booking from the link.
    static func newClient(for booking: IncomingBooking) -> Client {
        Client(
            name: booking.client.name, phoneE164: booking.client.phone.trimmingCharacters(in: .whitespaces),
            email: booking.client.email,
            source: .bookingLink, createdAt: booking.createdAt
        )
    }

    private static func inCalendar(_ booking: IncomingBooking) -> Bool {
        [.confirmed, .completed, .noShow].contains(booking.status)
    }
}
