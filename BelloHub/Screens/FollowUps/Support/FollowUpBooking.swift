//
//  FollowUpBooking.swift
//  BelloHub
//

import Foundation

/// What "Book" on a queue card hands to New appointment (WORK-16): the client and the service that is due, so she
/// does not pick it again, and for a treatment plan's session also the plan and the day its interval gives (D62-9).
/// The time stays hers to choose; New appointment falls back to her first service when the due one was removed or
/// switched off, and opens today when the plan's day is past.
enum FollowUpBooking {
    static func sheet(for item: FollowUpItem) -> AgendaSheet {
        .newAppointment(
            clientID: item.clientID, startsAt: nil,
            prefill: NewAppointmentPrefill(
                serviceID: item.serviceID, sessionPlanID: item.sessionPlanID, day: item.suggestedDay
            )
        )
    }
}
