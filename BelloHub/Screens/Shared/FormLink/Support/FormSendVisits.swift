//
//  FormSendVisits.swift
//  BelloHub
//

import Foundation

/// Which visit a form or consent link goes to (D188, H2.2), with no IO: when the client has a booking still to come,
/// the link goes to the next one, so the page names it and her photos land in it; she can choose another, or none.
enum FormSendVisits {
    /// The client's visits still to come, soonest first: booked or confirmed, not started yet.
    static func upcoming(_ appointments: [Appointment], now: Date) -> [Appointment] {
        appointments
            .filter { ($0.status == .booked || $0.status == .confirmed) && $0.startsAt > now }
            .sorted { ($0.startsAt, $0.id.uuidString) < ($1.startsAt, $1.id.uuidString) }
    }

    /// The visit a new link starts with: the next one, nil when none is booked.
    static func preselected(_ upcoming: [Appointment]) -> Appointment? {
        upcoming.first
    }

    /// The visit as the link keeps it: her time zone, since the agenda keeps every time in hers.
    static func visit(_ appointment: Appointment?, timeZoneID: String) -> FormLinkVisit? {
        appointment.map { FormLinkVisit($0, timeZoneID: timeZoneID) }
    }
}
