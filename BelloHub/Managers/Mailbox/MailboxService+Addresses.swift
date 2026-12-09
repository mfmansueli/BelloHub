//
//  MailboxService+Addresses.swift
//  BelloHub
//

import Foundation

/// D236: the address of a home visit, sent sealed by the client from the booking page after booking (or with a move).
/// It is filed on the visit of that booking only, sealed in the vault with it, and a newer one replaces an older one.
/// SEC-03: the booking inside the envelope must be the one the server tied the item to. A visit this iPhone does not
/// have yet (the booking's first sync has not brought it) waits: the item stays on the server and is tried again on
/// every sync. Nothing rings and no toast names anyone (the booking or its move already did, with generic words).
extension MailboxService {
    func processAddress(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? AddressPayload.decode(plaintext), payload.bookingId == item.bookingId else {
            return record(item, .badPayload)
        }
        guard let repository = vault.repository else { return }
        do {
            guard var visit = try await repository.linkedAppointments().first(where: { $0.bookingID == item.bookingId })
            else { return }
            if payload.address.isNewer(than: visit.visitAddress) {
                visit.visitAddress = payload.address
                visit.updatedAt = currentDate()
                try await repository.save(visit)
            }
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
        } catch {
            report(error)
        }
    }
}
