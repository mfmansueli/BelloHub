//
//  TreatmentFlowViewModel+BookingLink.swift
//  BelloHub
//

import Foundation

/// A visit written from the profile, Home or Alerts names no booking, but it usually is today's booking of that client.
/// When exactly one booking fits (`BookingForVisit`) the visit is linked to it, and she can say "Not this booking";
/// when several fit she is asked which. Only before the record is first stored: a stored record keeps its link, and a
/// record left without one is linked later from the visit's menu.
extension TreatmentFlowViewModel {
    /// The booking can still be chosen or undone here.
    var canChangeBooking: Bool { request.appointmentID == nil && savedRecord == nil }

    /// Called by `load` when the flow names no booking and no record.
    func suggestBooking(appointments: [Appointment], records: [TreatmentRecord]) {
        guard request.appointmentID == nil, appointment == nil, savedRecord == nil else { return }
        switch BookingForVisit.match(appointments: appointments, records: records, now: now(), calendar: calendar) {
        case .none:
            break
        case .one(let booking):
            appointment = booking
            bookingAutoLinked = true
        case .several(let bookings):
            bookingChoices = bookings
        }
    }

    /// Her answer: one of the bookings, or none (the visit stays a walk-in). The booking brings its own service, even
    /// over one she had chosen: what was booked is what the calendar and the visit say. Without the booking hers is
    /// back.
    func chooseBooking(_ booking: Appointment?) {
        guard canChangeBooking else { return }
        bookingChoices = []
        bookingAutoLinked = false
        appointment = booking
        let before = service
        if let booking {
            performedAt = min(booking.startsAt, now())
            takeServiceOfBooking()
        } else if let mine = replacedService {
            service = mine
            replacedService = nil
        }
        refreshSuggestedPlan()
        guard service != before else { return }
        nextWeeks = NextSessionRules.suggestedWeeks(serviceFollowUpWeeks: service?.followUpWeeks)
        buildFieldsKeepingAnswers()
        prefillAftercare()
    }

    /// `load`: the booking found by itself is the visit's, whatever service the flow was opened with.
    func takeServiceOfAutoLink() {
        if bookingAutoLinked { takeServiceOfBooking() }
    }

    /// The booking's service, and the one it replaced when she had chosen another. A booking with no service of her
    /// list keeps its own name (`serviceName`).
    func takeServiceOfBooking() {
        guard let appointment else { return }
        let booked = appointment.serviceID.flatMap { id in services.first { $0.id == id } }
        guard service?.id != appointment.serviceID || service == nil else { return }
        // A service deleted since: the name the booking kept says it.
        if let service { replacedService = service }
        service = booked
    }

    /// Days are cut in the business time zone, like the calendar's.
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }
}
