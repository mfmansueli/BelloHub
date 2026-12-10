//
//  AddressPayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of an `address` envelope (D236, docs/06-PRIVACY-SECURITY.md section 3.4): the address of a home
/// visit the client typed on the booking page, sent sealed after the booking (or with a move). Only the shape and the
/// lengths are checked; the text is hers, shown as she wrote it.
struct AddressPayload: Equatable, Sendable {
    /// The page's limits per field (web/src/app/booking/homeAddress.ts `ADDRESS_MAX`).
    static let limits = (street: 120, extra: 80, area: 80, city: 80, postal: 12, directions: 300)

    let bookingId: String
    let address: VisitAddress

    enum Failure: Error, Equatable {
        case notAnObject
        case wrongSchema
        case noBooking
        case noAddress
    }

    /// Reads schema 1. Throws `Failure` when the JSON is not an address, or the street or the city is missing.
    static func decode(_ data: Data) throws(Failure) -> AddressPayload {
        guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            throw .notAnObject
        }
        guard let schema = object["schema"] as? Int, schema == 1 else { throw .wrongSchema }
        guard let bookingId = object["bookingId"] as? String, !bookingId.isEmpty else { throw .noBooking }
        guard let fields = object["address"] as? [String: Any] else { throw .noAddress }
        let street = text(fields["street"], limit: limits.street)
        let city = text(fields["city"], limit: limits.city)
        let country = text(fields["country"], limit: 2).uppercased()
        guard !street.isEmpty, !city.isEmpty, country.count == 2 else { throw .noAddress }
        return AddressPayload(bookingId: bookingId, address: VisitAddress(
            country: country, street: street, extra: optional(fields["extra"], limit: limits.extra),
            area: optional(fields["area"], limit: limits.area), city: city,
            postal: optional(fields["postal"], limit: limits.postal),
            directions: optional(fields["directions"], limit: limits.directions),
            submittedAt: (object["submittedAt"] as? String).flatMap(PayloadInstant.parse)
        ))
    }

    /// Trimmed, direction marks removed (they could reorder what she reads), at most `limit` characters.
    private static func text(_ value: Any?, limit: Int) -> String {
        let raw = (value as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return String(BidiIsolate.withoutDirectionMarks(raw).prefix(limit))
    }

    private static func optional(_ value: Any?, limit: Int) -> String? {
        let cleaned = text(value, limit: limit)
        return cleaned.isEmpty ? nil : cleaned
    }
}
