//
//  ServiceOptionPayload.swift
//  BelloHub
//

import Foundation

/// An option of a visit as the server keeps it on a booking (D183): `registerManualBooking` and
/// `updateBookingByOwner` send it, and a booking from the link carries it back. The minutes and price are what she
/// published or booked, never typed by the client.
struct ServiceOptionPayload: Hashable, Codable, Sendable {
    let id: String
    let name: String
    let minutes: Int
    var price: Decimal?

    init(id: String, name: String, minutes: Int, price: Decimal? = nil) {
        self.id = id
        self.name = name
        self.minutes = minutes
        self.price = price
    }

    init(_ option: AppointmentServiceOption) {
        self.init(id: option.optionID.uuidString.lowercased(), name: option.name, minutes: option.minutes,
                  price: option.priceAmount)
    }

    /// The visit's copy of this option; nil for an id that is not a UUID.
    var snapshot: AppointmentServiceOption? {
        UUID(uuidString: id).map {
            AppointmentServiceOption(optionID: $0, name: name, minutes: minutes, priceAmount: price)
        }
    }

    /// What a visit sends of its options: nil without options, or when they would not pass the server's checks (each
    /// 5 to 720 minutes, at most 20, adding up to `serviceMinutes`); the visit's length is sent either way.
    static func payloads(of appointment: Appointment, serviceMinutes: Int?) -> [Self]? {
        guard let options = appointment.serviceOptions, !options.isEmpty,
              options.count <= ServiceOptionRules.maximumOptions,
              options.allSatisfy({ (5...720).contains($0.minutes) }),
              options.reduce(0, { $0 + $1.minutes }) == serviceMinutes else { return nil }
        return options.map(Self.init)
    }
}
