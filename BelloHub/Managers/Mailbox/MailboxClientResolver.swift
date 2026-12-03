//
//  MailboxClientResolver.swift
//  BelloHub
//

import Foundation

/// Reads what `MailboxClientMatcher` needs from the vault (her clients and visits) and the booking inbox (the booking
/// the item names), so `MailboxService` can name the client of a health form, a check-in or a request.
@MainActor
struct MailboxClientResolver {
    let vault: VaultService
    let bookings: BookingSyncService
    var phones = PhoneMatcher.app

    private static let anyTime = DateInterval(start: Date(timeIntervalSince1970: 0), end: .distantFuture)

    /// `bookingID` is the one the server tied to the item (SEC-03). Nothing found while the vault is closed.
    func find(bookingID: String, typedPhone: String? = nil, name: String? = nil) async throws -> MailboxClientFinding {
        guard let repository = vault.repository else { return MailboxClientFinding() }
        let booking = bookings.snapshot.booking(id: bookingID)
        return MailboxClientMatcher.find(
            bookingID: bookingID, typedPhone: typedPhone, name: name, booking: booking,
            appointments: try await repository.loadAppointments(in: Self.anyTime),
            clients: try await repository.allClients(),
            phones: phones,
            unconfirmed: UnprovenBookings.isUnconfirmed(booking, answered: bookings.snapshot.identityAnswered)
        )
    }

    /// Whose a check-in or a request is: the visit of its booking for sure, else who it looks like; a request's typed
    /// phone has to agree (SEC-04).
    func find(for message: MailboxMessage) async throws -> MailboxClientFinding {
        let typedPhone: String? = if case .dataRequest(_, _, let phone, _) = message.content { phone } else { nil }
        return try await find(bookingID: message.bookingId, typedPhone: typedPhone)
    }
}
