//
//  MailboxClientMatcher.swift
//  BelloHub
//

import Foundation

/// The one rule that names the client of a sealed item (a health form, a check-in, a copy or deletion request), so the
/// inbox can open her record. A phone number or a name typed on a page is a hint, never an identity (D82, SEC-03,
/// SEC-04):
/// - **sure** (`match`): her own visit of the item's booking, by the booking id the server tied to the item (never one
///   written inside the envelope); a check-in also names that visit. Not while that booking's phone is unproven and
///   she has not said whose it is (`unconfirmed`, `UnprovenBookings`): then the visit's client is only likely;
/// - **likely** (`likely`): the client whose phone is the booking's (the booking she has from the server, still a
///   request or not yet on her calendar), or, for an older form whose booking is gone from the phone, the only client
///   with its name. The card says "Looks like {name}" and nothing is filed until she confirms;
/// - a data request's typed phone counts only when it is the found client's number on file or the booking's own, as a
///   whole international number (never by its ending, D157): otherwise the request names nobody and its card offers no
///   answer.
/// Pure.
enum MailboxClientMatcher {
    /// Everything the inbox needs to know about one item. `typedPhone` is a data request's; `name` an older form's;
    /// `unconfirmed`: the booking's phone is unproven and she has not answered whose it is (D82); `phones` compares the
    /// numbers.
    static func find(
        bookingID: String, typedPhone: String? = nil, name: String? = nil, booking: IncomingBooking?,
        appointments: [Appointment], clients: [Client], phones: PhoneMatcher, unconfirmed: Bool = false
    ) -> MailboxClientFinding {
        let visit = match(bookingID: bookingID, appointments: appointments, clients: clients)
        let sure = unconfirmed && wasHerClientBefore(visit, booking: booking, clients: clients) ? nil : visit
        let likely = sure == nil
            ? visit ?? likely(name: name, booking: booking, clients: clients, phones: phones) : nil
        guard let typedPhone, let found = sure ?? likely else {
            return MailboxClientFinding(match: sure, likely: likely)
        }
        let client = clients.first { $0.id == found.clientID }
        guard numberAgrees(typedPhone, client: client, booking: booking, phones: phones) else {
            return MailboxClientFinding(numberMismatch: true)
        }
        return MailboxClientFinding(match: sure, likely: likely)
    }

    /// Sure: the newest of her visits that came from `bookingID`, of a client still on the phone.
    static func match(bookingID: String, appointments: [Appointment], clients: [Client]) -> MailboxClientMatch? {
        guard !bookingID.isEmpty else { return nil }
        let known = Set(clients.map(\.id))
        return appointments.filter { $0.bookingID == bookingID && known.contains($0.clientID) }
            .max { $0.startsAt < $1.startsAt }
            .map(MailboxClientMatch.init(visit:))
    }

    /// D82 asks "Is this {client}?" only of a visit put on a client she had before the booking (`UnprovenBookings`). A
    /// client the booking itself made is whoever booked, so nothing waits on an answer that is never asked (the owner's
    /// 2026-12-07 booking: the photo the client sent after booking never reached his record).
    private static func wasHerClientBefore(
        _ visit: MailboxClientMatch?, booking: IncomingBooking?, clients: [Client]
    ) -> Bool {
        guard let visit, let booking else { return true }
        guard let client = clients.first(where: { $0.id == visit.clientID }) else { return true }
        return client.createdAt < booking.createdAt
    }

    /// Likely, for her to confirm: the one client with the booking's phone; with no booking on the phone, the one
    /// client with `name` (ignoring case and accents). A booking whose phone is no client never falls back to the name.
    static func likely(
        name: String?, booking: IncomingBooking?, clients: [Client], phones: PhoneMatcher
    ) -> MailboxClientMatch? {
        if let booking {
            let same = matching(booking, in: clients, phones: phones)
            return same.count == 1 ? MailboxClientMatch(clientID: same[0].id) : nil
        }
        guard let name = name?.trimmingCharacters(in: .whitespaces), !name.isEmpty else { return nil }
        let named = clients.filter {
            $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        return named.count == 1 ? MailboxClientMatch(clientID: named[0].id) : nil
    }

    /// Her clients with the booking's phone, for her to confirm one. The same text counts too, even when it is no
    /// number any more: that is how the importer puts a booking on its client (`BookingImporter`).
    private static func matching(
        _ booking: IncomingBooking, in clients: [Client], phones: PhoneMatcher
    ) -> [Client] {
        guard let text = BookingImporter.normalized(booking.client.phone) else { return [] }
        let wanted = phones.canonical(text)
        return clients.filter { client in
            guard let stored = BookingImporter.normalized(client.phoneE164) else { return false }
            return stored == text || (wanted != nil && phones.canonical(stored) == wanted)
        }
    }

    /// SEC-04: a typed phone counts only when it is the client's number on file or the booking's own.
    static func numberAgrees(
        _ typed: String, client: Client?, booking: IncomingBooking?, phones: PhoneMatcher
    ) -> Bool {
        phones.isSame(typed, client?.phoneE164) || phones.isSame(typed, booking?.client.phone)
    }
}
