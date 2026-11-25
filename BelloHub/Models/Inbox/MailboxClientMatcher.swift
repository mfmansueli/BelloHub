//
//  MailboxClientMatcher.swift
//  BelloHub
//

import Foundation

/// The one rule that names the client of a sealed item (a health form, a check-in, a copy or deletion request), so the
/// inbox can open her record. Strongest first:
/// 1. the visit on the phone that came from the item's booking (a check-in also names that visit);
/// 2. the booking the server sent, by its phone; a booking that is still a request has no client yet, and then only
///    the phone the client typed can still name her;
/// 3. the phone the client typed (a data request): the same digits, or, when one of them was typed without the
///    country code, the only client whose number ends with the other (at least `minimumSuffixDigits`);
/// 4. for an older health form only, the name it carried, when exactly one client has it.
/// Nil when nothing is sure: the inbox then asks her to choose. Pure.
enum MailboxClientMatcher {
    /// A shorter number than this is never matched by its ending.
    static let minimumSuffixDigits = 8

    static func match(
        bookingID: String, typedPhone: String? = nil, name: String? = nil, booking: IncomingBooking?,
        appointments: [Appointment], clients: [Client]
    ) -> MailboxClientMatch? {
        let known = Set(clients.map(\.id))
        if !bookingID.isEmpty,
           let visit = appointments.filter({ $0.bookingID == bookingID && known.contains($0.clientID) })
               .max(by: { $0.startsAt < $1.startsAt }) {
            return MailboxClientMatch(visit: visit)
        }
        if let booking, let client = byPhone(booking.client.phone, in: clients, allowsSuffix: false) {
            return MailboxClientMatch(clientID: client.id)
        }
        if let typedPhone, let client = byPhone(typedPhone, in: clients, allowsSuffix: true) {
            return MailboxClientMatch(clientID: client.id)
        }
        guard booking == nil, let name = name?.trimmingCharacters(in: .whitespaces), !name.isEmpty else { return nil }
        let named = clients.filter {
            $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        return named.count == 1 ? MailboxClientMatch(clientID: named[0].id) : nil
    }

    /// The only digits of a phone number, as it was typed or stored.
    static func digits(_ phone: String?) -> String {
        String((phone ?? "").filter(\.isASCIIDigit))
    }

    // MARK: - Private

    private static func byPhone(_ phone: String, in clients: [Client], allowsSuffix: Bool) -> Client? {
        let wanted = digits(phone)
        guard !wanted.isEmpty else { return nil }
        let exact = clients.filter { digits($0.phoneE164) == wanted }
        if exact.count == 1 { return exact[0] }
        guard exact.isEmpty, allowsSuffix else { return nil }
        let ending = clients.filter { client in
            let own = digits(client.phoneE164)
            guard !own.isEmpty else { return false }
            let shorter = own.count < wanted.count ? own : wanted
            let longer = own.count < wanted.count ? wanted : own
            return shorter.count >= minimumSuffixDigits && longer.hasSuffix(shorter)
        }
        return ending.count == 1 ? ending[0] : nil
    }
}

private extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}
