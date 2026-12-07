//
//  BookingPackagePlan.swift
//  BelloHub
//

import Foundation

/// D184: a client who books a package on the page gets a treatment plan in her record: that many sessions of the
/// package's service, that far apart, starting with the booked visit. Pure. `BookingImporter` calls it once, for a
/// booking the phone never saw, and links that first visit to the plan.
///
/// The plan's id comes from the booking's id, so a sync that is repeated after a write failed rebuilds the same plan,
/// never a second one. `BookingSyncService` also skips a plan the vault already has, so her later changes to it stay.
enum BookingPackagePlan {
    /// The plan of `booking`; nil for a booking that is not a package.
    static func plan(for booking: IncomingBooking, clientID: UUID, services: [Service]) -> SessionPlan? {
        guard let package = booking.package else { return nil }
        let service = UUID(uuidString: package.serviceId).flatMap { id in services.first { $0.id == id } }
        return SessionPlan(
            id: id(forBooking: booking.id), clientID: clientID, name: "", serviceID: service?.id,
            serviceName: service?.name ?? booking.serviceName,
            totalSessions: clamped(package.sessions, to: PackageTerms.sessionsRange),
            intervalWeeks: clamped(package.intervalWeeks, to: PackageTerms.intervalWeeksRange),
            startDate: booking.startsAt, remindToRebook: true
        )
    }

    /// The same id for the same booking, on every sync and every iPhone (a name-based UUID, version 5 layout).
    static func id(forBooking bookingID: String) -> UUID {
        StableUUID.make("bellohub.sessionPlan.\(bookingID)")
    }

    /// The server checks the sizes too; this keeps an odd value from an older server out of the plan form.
    private static func clamped(_ value: Int, to range: ClosedRange<Int>) -> Int {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
