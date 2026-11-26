//
//  BookingSyncService+Identity.swift
//  BelloHub
//

import Foundation

/// D82 (SEC-05): her answer to "Is this {client}?" for a booking whose phone nobody proved (`UnprovenBookings`).
/// Kept in the per-user cache with the snapshot, as booking ids only.
extension BookingSyncService {
    /// It is her client: the visit stays on that client, and what comes through its booking is filed as usual.
    func confirmIdentity(bookingID: String) {
        changeSnapshot { $0.identityAnswered.insert(bookingID) }
    }

    /// Somebody else: a new client from what was typed on the page takes the booking's visits. Throws when the vault
    /// is closed or a write fails; nothing is answered then, so the question stays.
    func keepApart(bookingID: String) async throws {
        guard let booking = snapshot.booking(id: bookingID) else { return }
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        let client = UnprovenBookings.newClient(for: booking)
        try await repository.save(client)
        for var visit in try await repository.linkedAppointments() where visit.bookingID == bookingID {
            visit.clientID = client.id
            try await appointments.book(visit)
        }
        changeSnapshot { $0.identityAnswered.insert(bookingID) }
        await clientsDidArrive?()
    }
}
