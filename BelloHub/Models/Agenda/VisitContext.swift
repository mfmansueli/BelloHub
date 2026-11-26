//
//  VisitContext.swift
//  BelloHub
//

import Foundation

/// A visit and the client it belongs to: what every screen about one appointment starts from (`VisitReader` reads
/// it; the pure `AppointmentRecords` and `PreVisitChecklist` take it).
struct VisitContext: Equatable, Sendable {
    let appointment: Appointment
    let client: Client
}
