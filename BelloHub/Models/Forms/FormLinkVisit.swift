//
//  FormLinkVisit.swift
//  BelloHub
//

import Foundation

/// The appointment a form or consent link was sent for (D188, D and H2.2): the page names it ("For your appointment on
/// Thu 10 Dec, 14:00"), and the client's photos land in it. The server gets only the start and her time zone, never
/// the client or the service (`createFormLink.visit`); which appointment it is stays here, in her vault.
struct FormLinkVisit: Hashable, Codable, Sendable {
    /// The appointment in her agenda. Nil when only the time is known.
    var appointmentID: UUID?
    var startsAt: Date
    /// Her time zone (an IANA id), so the page prints the visit's own local time wherever the client opens it.
    var timeZoneID: String

    init(appointmentID: UUID? = nil, startsAt: Date, timeZoneID: String) {
        self.appointmentID = appointmentID
        self.startsAt = startsAt
        self.timeZoneID = timeZoneID
    }

    init(_ appointment: Appointment, timeZoneID: String) {
        self.init(appointmentID: appointment.id, startsAt: appointment.startsAt, timeZoneID: timeZoneID)
    }

    /// The visit's record among the client's, where a photo the client sent for it lands (C5). Nil while the visit
    /// has no record yet: the photo then waits in "Photos without a visit", which she already organizes.
    func recordID(among records: [TreatmentRecord]) -> UUID? {
        guard let appointmentID else { return nil }
        return records.first { $0.appointmentID == appointmentID }?.id
    }
}
