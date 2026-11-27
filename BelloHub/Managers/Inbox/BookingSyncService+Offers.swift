//
//  BookingSyncService+Offers.swift
//  BelloHub
//

import Foundation

/// The two writes that hold a time for one person (2.9 waitlist offers, 2.10 "Suggest another time"). Each needs the
/// server's answer at once (the held time and its one-time key), so neither is queued: offline it fails and says so.
/// The key is kept in the snapshot until the hold expires, so the link can be sent again after she left the screen
/// (HOME-05); the server keeps only its hash.
extension BookingSyncService {
    /// Offers a time to somebody waiting (2.9).
    func offer(_ offer: WaitlistOffer, serviceName: String) async throws -> WaitlistOfferOutcome {
        let outcome = try await repository.offerWaitlistSlot(offer)
        guard case .offered(let holdKey, let expiresAt) = outcome else { return outcome }
        let moment = now()
        changeSnapshot { snapshot in
            if let index = snapshot.waitlist.firstIndex(where: { $0.id == offer.waitlistId }) {
                snapshot.waitlist[index].status = .offered
                snapshot.waitlist[index].offeredAt = moment
            }
            snapshot.keep(
                HeldOffer(
                    kind: .waitlist, targetID: offer.waitlistId, holdKey: holdKey, startsAt: offer.startsAt,
                    expiresAt: expiresAt, serviceName: serviceName
                ),
                now: moment
            )
        }
        return outcome
    }

    /// "Suggest another time": the request reads as declined as soon as the server took the suggestion.
    func suggest(bookingID: String, startsAt: Date) async throws -> BookingSuggestionOutcome {
        let outcome = try await repository.suggestBookingTime(bookingId: bookingID, startsAt: startsAt)
        guard case .suggested(let holdKey, let expiresAt) = outcome else { return outcome }
        let moment = now()
        changeSnapshot { snapshot in
            snapshot.keep(
                HeldOffer(
                    kind: .suggestion, targetID: bookingID, holdKey: holdKey, startsAt: startsAt,
                    expiresAt: expiresAt, serviceName: snapshot.booking(id: bookingID)?.serviceName ?? ""
                ),
                now: moment
            )
            if let index = snapshot.bookings.firstIndex(where: { $0.id == bookingID }) {
                snapshot.bookings[index].status = .declined
                snapshot.bookings[index].updatedAt = moment
            }
        }
        return outcome
    }
}
