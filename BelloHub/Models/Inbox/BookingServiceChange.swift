//
//  BookingServiceChange.swift
//  BelloHub
//

import Foundation

/// WORK-07: the new service of a visit the booking site knows, as `updateBookingByOwner` takes it. Only her catalog
/// (service, add-ons, guests, timing) and the new end: nothing from the client record. Kept in the outbound queue, so
/// it is `Codable`; the start never changes here (a new time is `moveBookingByOwner`).
struct BookingServiceChange: Hashable, Codable, Sendable {
    struct AddOn: Hashable, Codable, Sendable {
        let id: String
        let name: String
        let minutes: Int
    }

    let bookingId: String
    let serviceName: String
    let serviceId: String?
    let serviceMinutes: Int
    /// D183: the new service's options, adding up to `serviceMinutes`; nil (also in older queued changes) for none.
    let serviceOptions: [ServiceOptionPayload]?
    let addOns: [AddOn]
    let guestCount: Int
    let timing: VisitTiming?
    let endsAt: Date

    /// The change for `appointment` as it is now; nil without a booking or when its service length cannot be told
    /// (an old visit with no service minutes whose length does not divide evenly).
    init?(appointment: Appointment) {
        guard let bookingID = appointment.bookingID,
              let minutes = Self.serviceMinutes(of: appointment), minutes >= 5 else { return nil }
        bookingId = bookingID
        serviceName = String(appointment.serviceName.prefix(400))
        serviceId = appointment.serviceID?.uuidString.lowercased()
        serviceMinutes = minutes
        serviceOptions = ServiceOptionPayload.payloads(of: appointment, serviceMinutes: minutes)
        addOns = appointment.addOns.map {
            AddOn(id: $0.addOnID.uuidString.lowercased(), name: $0.name, minutes: $0.minutes)
        }
        guestCount = appointment.numberOfGuests
        timing = appointment.serviceTiming
        endsAt = appointment.endsAt
    }

    /// The length of the service itself, for one person: the stored one, else what is left of the visit's length
    /// once add-ons are taken out, split between the client and her guests (nil when it does not split evenly).
    /// The one rule for both server calls that snapshot a visit's offer (`registerManualBooking` too).
    static func serviceMinutes(of appointment: Appointment) -> Int? {
        if let minutes = appointment.serviceMinutes { return minutes }
        let people = appointment.numberOfGuests + 1
        let remaining = appointment.totalMinutes - appointment.addOns.reduce(0) { $0 + $1.minutes }
        return remaining > 0 && remaining % people == 0 ? remaining / people : nil
    }
}
