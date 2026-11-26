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
/// - a data request's typed phone counts only when it is the found client's number on file or the booking's own, the
///   same digits (never by its ending): otherwise the request names nobody and its card offers no answer.
/// Pure.
enum MailboxClientMatcher {
    /// Everything the inbox needs to know about one item. `typedPhone` is a data request's; `name` an older form's;
    /// `unconfirmed`: the booking's phone is unproven and she has not answered whose it is (D82).
    static func find(
        bookingID: String, typedPhone: String? = nil, name: String? = nil, booking: IncomingBooking?,
        appointments: [Appointment], clients: [Client], unconfirmed: Bool = false
    ) -> MailboxClientFinding {
        let visit = match(bookingID: bookingID, appointments: appointments, clients: clients)
        let sure = unconfirmed ? nil : visit
        let likely = sure == nil ? (visit ?? likely(name: name, booking: booking, clients: clients)) : nil
        guard let typedPhone, let found = sure ?? likely else {
            return MailboxClientFinding(match: sure, likely: likely)
        }
        let client = clients.first { $0.id == found.clientID }
        guard numberAgrees(typedPhone, client: client, booking: booking) else {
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

    /// Likely, for her to confirm: the one client with the booking's phone; with no booking on the phone, the one
    /// client with `name` (ignoring case and accents). A booking whose phone is no client never falls back to the name.
    static func likely(name: String?, booking: IncomingBooking?, clients: [Client]) -> MailboxClientMatch? {
        if let booking {
            let wanted = digits(booking.client.phone)
            guard !wanted.isEmpty else { return nil }
            let same = clients.filter { digits($0.phoneE164) == wanted }
            return same.count == 1 ? MailboxClientMatch(clientID: same[0].id) : nil
        }
        guard let name = name?.trimmingCharacters(in: .whitespaces), !name.isEmpty else { return nil }
        let named = clients.filter {
            $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        return named.count == 1 ? MailboxClientMatch(clientID: named[0].id) : nil
    }

    /// SEC-04: a typed phone counts only when it is the client's number on file or the booking's own.
    static func numberAgrees(_ typed: String, client: Client?, booking: IncomingBooking?) -> Bool {
        samePhone(typed, client?.phoneE164) || samePhone(typed, booking?.client.phone)
    }

    /// The same digits, both present. Never an ending: a missing country code is a different number here.
    static func samePhone(_ first: String?, _ second: String?) -> Bool {
        let wanted = digits(first)
        return !wanted.isEmpty && wanted == digits(second)
    }

    /// The only digits of a phone number, as it was typed or stored.
    static func digits(_ phone: String?) -> String {
        String((phone ?? "").filter(\.isASCIIDigit))
    }
}

private extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}
