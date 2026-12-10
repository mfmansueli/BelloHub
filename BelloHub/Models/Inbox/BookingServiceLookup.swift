//
//  BookingServiceLookup.swift
//  BelloHub
//

import Foundation

/// Which of her services a booking from her page is for: the one with the booking's id; when that id is no longer on
/// her list (a copy merged into another, D211, or a page not yet published again), the one with the same name, so the
/// visit still points at the service she keeps. Nil when neither is there: the visit keeps the booked name.
struct BookingServiceLookup: Sendable {
    private let ids: Set<UUID>
    private let byName: [String: UUID]

    init(services: [Service]) {
        ids = Set(services.map(\.id))
        var byName: [String: UUID] = [:]
        for service in services where byName[NameFold.key(service.name)] == nil {
            byName[NameFold.key(service.name)] = service.id
        }
        self.byName = byName
    }

    func serviceID(for booking: IncomingBooking) -> UUID? {
        if let id = booking.serviceUUID, ids.contains(id) { return id }
        // An offer she typed by hand ("manual") never named one of her services: it keeps its own name only.
        guard booking.serviceUUID != nil else { return nil }
        return byName[NameFold.key(booking.serviceName)]
    }
}
