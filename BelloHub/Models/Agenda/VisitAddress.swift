//
//  VisitAddress.swift
//  BelloHub
//

import Foundation

/// D236: the client's address for a home visit, as she typed it on the booking page and sent it sealed (kind
/// `address`). Kept on the visit only, sealed in the vault with it (`Appointment.sensitiveKeys`): it says where a
/// client lives, so it never leaves this iPhone and her vault, and it is not copied to the client's record (a home
/// visit may be at a friend's or a hotel). Pure: the lines and the map search are built from the text alone.
struct VisitAddress: Codable, Hashable, Sendable {
    /// ISO region code of the address (her business country on the booking page).
    var country: String
    var street: String
    /// Apartment, floor, building.
    var extra: String?
    /// Neighbourhood (bairro, colonia, mahalle ...).
    var area: String?
    var city: String
    var postal: String?
    /// How to find it (gate code, landmark).
    var directions: String?
    /// When the client sent it: a newer one replaces an older one, never the other way round.
    var submittedAt: Date?

    /// The address in the order a person reads it: the street (and the apartment), the neighbourhood, then the city and
    /// the postal code in the region's order (`BusinessLocationFormat`). The country is left out.
    var lines: [String] {
        let clean = BusinessLocationFormat.clean
        let first = [clean(street), clean(extra ?? "")].filter { !$0.isEmpty }.joined(separator: ", ")
        let city = clean(city)
        let postal = clean(postal ?? "")
        let place: String = if postal.isEmpty {
            city
        } else if BusinessLocationFormat.cityFirstRegions.contains(country.uppercased()) {
            "\(city) \(postal)"
        } else {
            "\(postal) \(city)"
        }
        return [first, clean(area ?? ""), place].filter { !$0.isEmpty }
    }

    /// What the map apps search for: the lines and the country's English name, so the right country wins.
    var mapQuery: String {
        let country = Locale(identifier: "en_US").localizedString(forRegionCode: country.uppercased())
        return (lines + [country].compactMap { $0 }).joined(separator: ", ")
    }

    /// Whether this one should replace `other`: the newer by the client's own time; one without a time never wins.
    func isNewer(than other: VisitAddress?) -> Bool {
        guard let other else { return true }
        guard let mine = submittedAt else { return false }
        guard let theirs = other.submittedAt else { return true }
        return mine > theirs
    }
}
