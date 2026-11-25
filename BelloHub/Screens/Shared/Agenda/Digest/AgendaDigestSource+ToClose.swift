//
//  AgendaDigestSource+ToClose.swift
//  BelloHub
//

import Foundation

@MainActor
extension AgendaDigestSource {
    /// Past visits still booked (`VisitsToClose`), from the same data as the rest of the digest, so Home and Alerts
    /// list the same visits.
    func toClose(now: Date) -> [Appointment] {
        VisitsToClose.make(
            appointments: service.appointments, clients: service.clients, now: now, calendar: days.calendar
        )
    }
}
