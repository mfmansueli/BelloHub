//
//  HomeRotorEntries.swift
//  BelloHub
//

import Foundation

/// The stops of Home's "Visits" rotor (accessibility-excellence.md section 3, item 1): the next visit on the hero
/// card, then the rest of today, in time order, so a VoiceOver user goes visit to visit past the cards between them.
/// Home draws no free time of its own (the week row only counts them), so its "Free times" live on the calendar's day
/// view. Pure.
enum HomeRotorEntries {
    /// "10:00, Camila Rocha, Glow Facial"; a next visit on another day says the day first.
    static func visits(_ digest: AgendaDigest, formatters: Formatters) -> [RotorEntry] {
        var shown: [(visit: AgendaDigest.Visit, withDay: Bool)] = []
        if let next = digest.nextVisit { shown.append((next, !digest.nextIsToday)) }
        shown += digest.restOfToday.filter { $0.id != digest.nextVisit?.id }.map { ($0, false) }
        return shown
            .sorted { $0.visit.appointment.startsAt < $1.visit.appointment.startsAt }
            .map { item in
                let appointment = item.visit.appointment
                let day = item.withDay ? formatters.weekdayDayMonth(appointment.startsAt) : nil
                let parts = [day, formatters.time(appointment.startsAt), item.visit.clientName, appointment.serviceName]
                return RotorEntry(id: stopID(appointment.id), label: SpokenLabel.join(parts, locale: formatters.locale))
            }
    }

    /// The id a visit's element on Home carries.
    static func stopID(_ appointmentID: UUID) -> String {
        "home.visit.\(appointmentID.uuidString)"
    }
}
