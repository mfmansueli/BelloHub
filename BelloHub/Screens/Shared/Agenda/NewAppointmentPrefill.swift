//
//  NewAppointmentPrefill.swift
//  BelloHub
//

import Foundation

/// What a hand-off into New appointment already knows besides the client and the time: the service of the visit just
/// documented ("Book return"), or a reaction check after an incident. New appointment starts from it and she can
/// change everything; nothing is booked until she confirms.
struct NewAppointmentPrefill: Hashable, Sendable {
    var serviceID: UUID?
    var visitType = VisitType.treatment
}
