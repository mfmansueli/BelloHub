//
//  VisitsToClose.swift
//  BelloHub
//

import Foundation

/// The visits whose time has passed and that still say "booked" or "confirmed": nobody marked them completed, a
/// no-show or cancelled. Follow-ups, plan progress and "Records to complete" count only closed visits, so these are
/// listed on Home and in Alerts until she closes them, instead of staying "booked" in the past for ever. Pure: `now`
/// and the calendar are parameters.
enum VisitsToClose {
    /// How far back a visit left open is still listed: a year, so a visit she never closed does not quietly leave Home
    /// and Alerts after a month (JOURNEY-04). Older ones stay on the calendar and in the client's history, where the
    /// visit detail still closes them.
    static let lookbackDays = 365

    /// Newest first; only visits that are over (a visit still running is not "to close") of clients still in her list.
    static func make(appointments: [Appointment], clients: [Client], now: Date, calendar: Calendar) -> [Appointment] {
        let active = Set(clients.filter { !$0.isArchived }.map(\.id))
        let start = calendar.date(byAdding: .day, value: -lookbackDays, to: calendar.startOfDay(for: now)) ?? now
        return appointments
            .filter {
                AppointmentTransitions.canMoveOrCancel($0) && $0.endsAt <= now && $0.startsAt >= start
                    && active.contains($0.clientID)
            }
            .sorted { $0.startsAt > $1.startsAt }
    }
}
