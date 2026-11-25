//
//  AppointmentEditRules.swift
//  BelloHub
//

import Foundation

/// What she may change on a booked visit, and what the visit becomes (D62-7, WORK-07). Pure: the edit sheet asks here,
/// and `AppointmentService.edit` stores what `edited` returns.
///
/// A visit is editable while it holds its time (booked or confirmed); once completed, cancelled or a no-show it is
/// history. The time is changed through Reschedule, which already tells the booking site. The **service** changes on
/// any editable visit; for one the booking site knows, the new service reaches the server (`updateBookingByOwner`,
/// which re-checks her calendar) and the client is e-mailed. Her **private note** is hers only: it is stored encrypted
/// in the vault and never sent to the server or the client.
enum AppointmentEditRules {
    static func canEdit(_ appointment: Appointment) -> Bool {
        appointment.status.holdsTime
    }

    static func canChangeService(_ appointment: Appointment) -> Bool {
        canEdit(appointment)
    }

    /// The note as stored: trimmed, and nil when she left nothing.
    static func storedNote(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// `appointment` with her note and, when it may change, the new service: its name and timing are copied (a later
    /// edit of the service must not rewrite this visit), the add-ons and guests stay, and the length and the end
    /// follow the new service (`VisitDuration`). The start never moves here.
    static func edited(_ appointment: Appointment, service: Service?, note: String) -> Appointment {
        var result = appointment
        result.privateNote = storedNote(note)
        guard let service, service.id != appointment.serviceID, canChangeService(appointment) else { return result }
        let minutes = VisitDuration.totalMinutes(
            serviceMinutes: service.durationMinutes, addOnMinutes: appointment.addOns.map(\.minutes),
            // A link visit can carry guests the client booked with no names on the phone (`guestCount`).
            guests: appointment.numberOfGuests
        )
        result.serviceID = service.id
        result.serviceName = service.name
        result.serviceMinutes = service.durationMinutes
        result.serviceTiming = service.visitTiming
        result.totalMinutes = minutes
        result.endsAt = appointment.startsAt.addingTimeInterval(TimeInterval(minutes * 60))
        return result
    }

    /// Whether anything she would save differs from the stored visit.
    static func changes(_ appointment: Appointment, service: Service?, note: String) -> Bool {
        edited(appointment, service: service, note: note) != appointment
    }

    /// The other visits that still hold their time and that `edited` now runs into (a longer service).
    static func overlaps(_ edited: Appointment, among visits: [Appointment]) -> [Appointment] {
        visits.filter { other in
            // Strict: a visit that starts the minute this one ends does not overlap it.
            other.id != edited.id && other.status.holdsTime && other.startsAt < edited.endsAt
                && edited.startsAt < other.endsAt
        }
    }
}
