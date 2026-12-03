//
//  BookingForVisit.swift
//  BelloHub
//

import Foundation

/// Which of the client's bookings a visit record belongs to when she writes it without starting from the booking (from
/// the profile, Home or Alerts), and which bookings a record left without one can still be linked to. A record tied to
/// its booking is what clears "Visit with no record" and lets the agenda's "Open record" find it. Pure: `now` and the
/// calendar are parameters.
enum BookingForVisit {
    enum Match: Equatable, Sendable {
        case none
        /// Exactly one booking fits: the visit is linked to it, and she can undo that.
        case one(Appointment)
        /// More than one fits: she is asked which.
        case several([Appointment])
    }

    /// A booking that starts up to this long after now still counts as this visit (the client arrived early).
    static let earlyMinutes = 60

    /// The client's bookings on `day` that took or hold place (not cancelled or missed) and have no record yet,
    /// earliest first. `records` are the client's records; `excluding` is the record being linked itself.
    static func candidates(
        appointments: [Appointment], records: [TreatmentRecord], day: Date, excluding: UUID? = nil,
        calendar: Calendar
    ) -> [Appointment] {
        let written = Set(records.filter { $0.id != excluding }.compactMap(\.appointmentID))
        return appointments
            .filter {
                ($0.status.holdsTime || $0.status == .completed) && !written.contains($0.id)
                    && calendar.isDate($0.startsAt, inSameDayAs: day)
            }
            .sorted { $0.startsAt < $1.startsAt }
    }

    /// Today's candidates that have started, or start within `earlyMinutes`.
    static func match(
        appointments: [Appointment], records: [TreatmentRecord], now: Date, calendar: Calendar
    ) -> Match {
        let soon = now.addingTimeInterval(TimeInterval(earlyMinutes * 60))
        let fitting = candidates(appointments: appointments, records: records, day: now, calendar: calendar)
            .filter { $0.startsAt <= soon }
        switch fitting.count {
        case 0: return .none
        case 1: return .one(fitting[0])
        default: return .several(fitting)
        }
    }
}
