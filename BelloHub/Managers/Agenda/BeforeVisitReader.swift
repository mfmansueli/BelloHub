//
//  BeforeVisitReader.swift
//  BelloHub
//

import Foundation

/// Reads the visits `BeforeVisitSummary` shows, from the vault on this iPhone only.
@MainActor
struct BeforeVisitReader {
    let repository: any ClientRecordRepository

    /// The client's visits before `date`. `appointmentID` is the visit ahead, whose own record never counts.
    func visits(
        of clientID: UUID, before date: Date, appointmentID: UUID?, now: Date, list: ([String]) -> String
    ) async throws -> BeforeVisitSummary.Visits {
        let appointments = try await repository.appointments(for: clientID)
        let found = try await AppointmentRecordsReader(repository: repository).records(
            for: .init(clientID: clientID, appointmentID: appointmentID, startsAt: date), appointments: appointments,
            now: now, list: list
        )
        return BeforeVisitSummary.Visits(
            previousVisit: found.previousVisit,
            lastBooking: BeforeVisitSummary.lastBooking(of: clientID, before: date, in: appointments)
        )
    }
}
