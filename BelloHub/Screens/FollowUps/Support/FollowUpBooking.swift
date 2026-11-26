//
//  FollowUpBooking.swift
//  BelloHub
//

import Foundation

/// What "Book" on a queue card hands to New appointment (WORK-16): the client and the service that is due, so she
/// does not pick it again. The time stays hers to choose; New appointment falls back to her first service when the
/// due one was removed or switched off.
enum FollowUpBooking {
    static func sheet(for item: FollowUpItem) -> AgendaSheet {
        .newAppointment(
            clientID: item.clientID, startsAt: nil, prefill: NewAppointmentPrefill(serviceID: item.serviceID)
        )
    }
}
