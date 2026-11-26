//
//  NewAppointmentPrefill.swift
//  BelloHub
//

import Foundation

/// What a hand-off into New appointment already knows besides the client and the time: the service of the visit just
/// documented ("Book return"), a reaction check after an incident, or the next session of a treatment plan with the
/// day its interval gives. New appointment starts from it and she can change everything; nothing is booked until she
/// confirms.
struct NewAppointmentPrefill: Hashable, Sendable {
    var serviceID: UUID?
    var visitType = VisitType.treatment
    /// The treatment plan the visit is a session of (D62-9).
    var sessionPlanID: UUID?
    /// The day to open on when no time is known: the plan's suggested day. A day already past opens today.
    var day: Date?
}
