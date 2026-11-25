//
//  AppointmentActionRules.swift
//  BelloHub
//

import Foundation

/// Which actions a visit allows, and which one leads. Booking and record are separate: "Mark completed" closes the
/// booking, the record action (register, continue, open) documents the treatment, and neither requires the other.
/// While the visit runs, registering it leads; once it is over, closing the booking leads; a completed booking leads
/// to its record. A cancelled booking or a no-show has nothing to document.
enum AppointmentActionRules {
    /// After the record of a visit is finalized: offer to close its booking too while the booking is still open and
    /// its time has come (a record never closes it by itself; a visit that has not started cannot be completed).
    /// How long before the booked time the record (and its "before" photos) can be started: the client arrived early.
    static let earlyStartMinutes = BookingForVisit.earlyMinutes

    static func offersCompletionAfterRecord(_ appointment: Appointment, now: Date) -> Bool {
        AppointmentTransitions.canMoveOrCancel(appointment) && appointment.startsAt <= now
    }

    static func layout(
        for appointment: Appointment, record: AppointmentRecordState = .none, now: Date
    ) -> AppointmentActionLayout {
        let documentAction = record.action
        // Reschedule and Cancel appear only below this guard (`AppointmentTransitions.canMoveOrCancel`).
        guard AppointmentTransitions.canMoveOrCancel(appointment) else {
            guard appointment.status == .completed else {
                return AppointmentActionLayout(primary: nil, quick: [.message], secondary: [])
            }
            return AppointmentActionLayout(primary: documentAction, quick: [.message], secondary: [])
        }
        if now < appointment.startsAt {
            // The record and its "before" photos can start up to an hour early; a draft already started stays one
            // tap away whenever it was started.
            let opensEarly = appointment.startsAt.addingTimeInterval(TimeInterval(-earlyStartMinutes * 60))
            let quick: [AppointmentAction] = record != .none || now >= opensEarly
                ? [documentAction, .message, .runningLate] : [.message, .runningLate]
            return AppointmentActionLayout(primary: .beforeYouStart, quick: quick, secondary: [.reschedule, .cancel])
        }
        if now < appointment.endsAt {
            return AppointmentActionLayout(
                primary: documentAction, quick: [.complete, .beforeYouStart, .message],
                secondary: [.runningLate, .reschedule, .noShow, .cancel]
            )
        }
        return AppointmentActionLayout(
            primary: .complete, quick: [documentAction, .message], secondary: [.noShow, .reschedule, .cancel]
        )
    }
}
