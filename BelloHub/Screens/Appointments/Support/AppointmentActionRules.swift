//
//  AppointmentActionRules.swift
//  BelloHub
//

import Foundation

/// Which actions a visit allows, and which one leads. Booking and record are separate: "Mark as done" closes the
/// booking, the record action (register, continue, open) documents the treatment, and neither requires the other.
/// More than an hour ahead nothing leads (what she needs to know is on the screen itself, D127); from an hour before
/// and while the visit runs, registering it leads; once it is over, closing the booking leads; a completed booking
/// leads to its record. A cancelled booking or a no-show has nothing to document: its next step is booking a new time. Right
/// after she closes a visit, an undo for that close is offered (`AppointmentTransitions.canReopen`).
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
            let undo = AppointmentTransitions.canReopen(appointment, now: now) ? [undoAction(appointment.status)] : []
            guard appointment.status == .completed else {
                return AppointmentActionLayout(primary: .bookAgain, quick: [.message], secondary: undo)
            }
            return AppointmentActionLayout(primary: documentAction, quick: [.message], secondary: undo)
        }
        if now < appointment.startsAt {
            // The record and its "before" photos can start up to an hour early; a draft already started stays one
            // tap away whenever it was started.
            let opensEarly = appointment.startsAt.addingTimeInterval(TimeInterval(-earlyStartMinutes * 60))
            let canStartRecord = record != .none || now >= opensEarly
            return AppointmentActionLayout(
                primary: canStartRecord ? documentAction : nil, quick: [.message, .runningLate],
                secondary: [.reschedule, .cancel]
            )
        }
        if now < appointment.endsAt {
            return AppointmentActionLayout(
                primary: documentAction, quick: [.complete, .message],
                secondary: [.runningLate, .reschedule, .noShow, .cancel]
            )
        }
        return AppointmentActionLayout(
            primary: .complete, quick: [documentAction, .message], secondary: [.noShow, .reschedule, .cancel]
        )
    }

    private static func undoAction(_ status: AppointmentStatus) -> AppointmentAction {
        switch status {
        case .completed: .undoComplete
        case .noShow: .undoNoShow
        default: .undoCancel
        }
    }
}
