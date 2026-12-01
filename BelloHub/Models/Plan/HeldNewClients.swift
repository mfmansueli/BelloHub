//
//  HeldNewClients.swift
//  BelloHub
//

import Foundation

/// The new clients who booked online and wait for her because the plan is needed to take them (D61, owner
/// 2026-11-29): how many, and what their visits are worth, so Home's card and Plan's hero can show the money that waits
/// for the subscription. Pure, and the one owner of that count.
///
/// A request counts only when approving it would need the plan, the same rule `BookingRequestReason.planNeeded` and
/// `ClientRegistrationService.needsPlanForNewClient` follow: a phone none of her clients has, the free registrations
/// used, no active plan, and the plan known (a paying professional is never told her clients wait for a plan). The
/// clients must have been read: an empty list read too early would make every request look new.
///
/// The value is the sum of the requested services' prices from her catalog, in her currency (the catalog's only one):
/// a "from" price counts its base, a hidden or "on request" price she typed still counts (she knows it), a guest adds
/// the service again, and add-ons are left out (the inbox names them, the catalog prices are not read here). A request
/// whose service has no price adds nothing; when no price is known at all there is a count and no value. No client name
/// is kept, so nothing built from this can name one.
struct HeldNewClients: Equatable, Sendable {
    /// The held requests, oldest first: Home's "See requests" opens the one when there is one, and a new id brings the
    /// card back after she put it away (`RegistrationNudge`).
    let requestIDs: [String]
    /// New clients, one per phone: two requests from the same new phone are one client.
    let count: Int
    /// What the held visits are worth; nil when none of their services has a price.
    let value: Decimal?
    /// Her business currency, the one every catalog price is in.
    let currencyCode: String

    /// Her services and the currency their prices are in.
    struct Catalog: Sendable {
        let services: [Service]
        let currencyCode: String
    }

    /// Nil when nothing waits for the plan. `requests` are the booking requests still waiting for her answer;
    /// `clients` nil means they were not read yet.
    static func make(
        requests: [IncomingBooking], clients: [Client]?, catalog: Catalog, usage: RegistrationUsage, planKnown: Bool
    ) -> HeldNewClients? {
        guard planKnown, usage.isKnown, !usage.isUnlimited, usage.isFreeAllowanceUsed, let clients else { return nil }
        let held = requests.filter { request in
            let phone = request.client.phone.trimmingCharacters(in: .whitespaces)
            return !phone.isEmpty && ClientDuplicateRules.client(withPhone: phone, in: clients) == nil
        }
        guard !held.isEmpty else { return nil }
        let prices = Dictionary(
            catalog.services.map { ($0.id, $0.priceAmount) }, uniquingKeysWith: { first, _ in first }
        )
        let amounts = held.compactMap { request -> Decimal? in
            guard let id = request.serviceUUID, let price = prices[id] ?? nil else { return nil }
            return price * Decimal(max(request.guestCount, 0) + 1)
        }
        let phones = Set(held.map { $0.client.phone.trimmingCharacters(in: .whitespaces) })
        return HeldNewClients(
            requestIDs: held.sorted { $0.createdAt < $1.createdAt }.map(\.id), count: phones.count,
            value: amounts.isEmpty ? nil : amounts.reduce(0, +), currencyCode: catalog.currencyCode
        )
    }

    /// The one request when there is only one, for "See requests"; nil sends her to the list.
    var singleRequestID: String? { requestIDs.count == 1 ? requestIDs.first : nil }

    /// "R$ 240" in her currency and the reader's number style, isolated so it keeps its order inside Arabic text
    /// (docs/07 section 2.5); nil with no value.
    func valueText(locale: Locale) -> String? {
        value.map { amount in
            BidiIsolate.wrap(Formatters(locale: locale, timeZone: .gmt, currencyCode: currencyCode).moneyTotal(amount))
        }
    }
}
