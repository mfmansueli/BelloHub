//
//  AppointmentEditRules.swift
//  BelloHub
//

import Foundation

/// What she may change on a booked visit, and what the visit becomes (D62-7, WORK-07). Pure: the edit sheet asks here,
/// and `AppointmentService.edit` stores what `edited` returns.
///
/// A visit is editable while it holds its time (booked or confirmed); once completed, cancelled or a no-show it is
/// history. The time is changed through Reschedule, which already tells the booking site. The **service**, the
/// **add-ons** and the **number of guests** change on any editable visit; for one the booking site knows, the change
/// reaches the server (`updateBookingByOwner`, which re-checks her calendar) and the client is e-mailed. Guest
/// **names** are hers only (the server never has them, D48). Her **private note** is hers only too: it is stored
/// encrypted in the vault and never sent to the server or the client.
enum AppointmentEditRules {
    /// What the sheet holds when she presses Save.
    struct Change: Equatable, Sendable {
        /// The service chosen; nil keeps the visit's own.
        var service: Service?
        /// Its options she picked (D183); empty for a plain service.
        var options: [ServiceOption] = []
        var addOns: [AppointmentAddOn]
        var guests: [String]
        var note: String
        /// The treatment plan the visit is a session of (D62-9); `.keep` leaves its link as it is.
        var plan = PlanLink.keep
    }

    /// Her choice of plan on Edit appointment (FT-02). The link stays on the iPhone: the booking page never hears of
    /// plans, so a link visit's booking is not touched.
    enum PlanLink: Equatable, Sendable {
        case keep
        /// Puts the visit in this plan, or in none (nil).
        case set(UUID?)
    }

    static func canEdit(_ appointment: Appointment) -> Bool {
        appointment.status.holdsTime
    }

    static func canChangeService(_ appointment: Appointment) -> Bool {
        canEdit(appointment)
    }

    /// Add-ons and the number of guests: the same condition as the service, since all three set the length the
    /// booking site holds and `updateBookingByOwner` takes all three.
    static func canChangeExtras(_ appointment: Appointment) -> Bool {
        canChangeService(appointment)
    }

    /// The note as stored: trimmed, and nil when she left nothing.
    static func storedNote(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// The guest names the sheet starts with: one field per guest of the visit (a web booking knows how many, not
    /// their names).
    static func guestFields(of appointment: Appointment) -> [String] {
        let names = appointment.guests
        return names + Array(repeating: "", count: max(appointment.numberOfGuests - names.count, 0))
    }

    /// `appointment` with her note and only the note changed.
    static func edited(_ appointment: Appointment, service: Service?, note: String) -> Appointment {
        edited(appointment, change: Change(
            service: service, addOns: appointment.addOns, guests: guestFields(of: appointment), note: note
        ))
    }

    /// `appointment` with what she changed and is allowed to change: a new service's name and timing are copied (a
    /// later edit of the service must not rewrite this visit), and when the service, the add-ons or the number of
    /// guests change, the length and the end follow (`VisitDuration`). The start never moves here.
    static func edited(_ appointment: Appointment, change: Change) -> Appointment {
        var result = appointment
        result.privateNote = storedNote(change.note)
        // D278: a note the client wrote on the page is hers until the professional changes it; then it is her own.
        if result.privateNote != appointment.privateNote { result.noteByClient = nil }
        if case .set(let planID) = change.plan { result.sessionPlanID = planID }
        let extras = canChangeExtras(appointment)
        let names = change.guests.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if extras {
            if appointment.guestCount != nil {
                // A web booking counts its guests in `guestCount`; unnamed fields are not names to store.
                result.guestCount = names.count
                result.guests = names.allSatisfy(\.isEmpty) && appointment.guests.isEmpty ? [] : names
            } else {
                result.guests = names
            }
            result.addOns = change.addOns
        } else {
            // The number stays as booked; only the names she typed are kept, and nothing is stored when every field
            // is still empty (a web booking without names stays as it came).
            let count = appointment.numberOfGuests
            let kept = Array(names.prefix(count))
            let padded = kept + Array(repeating: "", count: max(count - kept.count, 0))
            result.guests = padded.allSatisfy(\.isEmpty) && appointment.guests.isEmpty ? [] : padded
        }
        // Another service, or other options of the same one (D183), is a change of service.
        let options = change.service.map { ServiceOptionRules.chosen(change.options.map(\.id), of: $0) } ?? []
        let newService = change.service.flatMap { service in
            let otherOptions = ServiceOptionRules.hasOptions(service)
                && options.map(\.id) != (appointment.serviceOptions ?? []).map(\.optionID)
            return (service.id != appointment.serviceID || otherOptions) && canChangeService(appointment)
                ? service : nil
        }
        if let newService {
            result.serviceID = newService.id
            result.serviceName = ServiceOptionRules.composedName(newService, chosen: options)
            result.serviceOptions = ServiceOptionRules.snapshot(options)
            result.serviceMinutes = ServiceOptionRules.minutes(newService, chosen: options)
            result.serviceTiming = newService.visitTiming
        }
        let lengthChanges = newService != nil || result.addOns != appointment.addOns
            || result.numberOfGuests != appointment.numberOfGuests
        guard lengthChanges else { return result }
        let minutes = VisitDuration.totalMinutes(
            serviceMinutes: newService.map { ServiceOptionRules.minutes($0, chosen: options) }
                ?? baseMinutes(of: appointment),
            addOnMinutes: result.addOns.map(\.minutes), guests: result.numberOfGuests
        )
        result.totalMinutes = minutes
        result.endsAt = appointment.startsAt.addingTimeInterval(TimeInterval(minutes * 60))
        return result
    }

    /// The service's own minutes in this visit: copied at booking time, else worked out from the length (older
    /// visits), the same way the booking registration does.
    static func baseMinutes(of appointment: Appointment) -> Int {
        if let minutes = appointment.serviceMinutes { return minutes }
        let rest = appointment.totalMinutes - appointment.addOns.reduce(0) { $0 + $1.minutes }
        return max(rest / (appointment.numberOfGuests + 1), 0)
    }

    /// Whether anything she would save differs from the stored visit.
    static func changes(_ appointment: Appointment, change: Change) -> Bool {
        edited(appointment, change: change) != appointment
    }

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
