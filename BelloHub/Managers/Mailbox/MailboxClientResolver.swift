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

    private static let anyTime = DateInterval(start: Date(timeIntervalSince1970: 0), end: .distantFuture)

    /// Nil when nothing is sure, or the vault is closed.
    func match(bookingID: String, typedPhone: String? = nil, name: String? = nil) async throws -> MailboxClientMatch? {
        guard let repository = vault.repository else { return nil }
        return MailboxClientMatcher.match(
            bookingID: bookingID, typedPhone: typedPhone, name: name, booking: bookings.snapshot.booking(id: bookingID),
            appointments: try await repository.loadAppointments(in: Self.anyTime),
            clients: try await repository.allClients()
        )
    }

    /// Whose a check-in or a request is: the visit of its booking, or the phone the client typed.
    func match(for message: MailboxMessage) async throws -> MailboxClientMatch? {
        let typedPhone: String? = if case .dataRequest(_, _, let phone, _) = message.content { phone } else { nil }
        return try await match(bookingID: message.bookingId, typedPhone: typedPhone)
    }
}
