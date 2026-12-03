//
//  AppointmentRecordsReader.swift
//  BelloHub
//

import Foundation

/// Reads one client's records, corrections and photos for an appointment and hands them to the pure
/// `AppointmentRecords`, like `PreVisitReader` does for the checklist. The appointment screen and "Before you start"
/// both use it, so they show the same previous visit.
@MainActor
struct AppointmentRecordsReader {
    let repository: any ClientRecordRepository

    func records(
        for visit: VisitContext, appointments: [Appointment], now: Date, list: ([String]) -> String
    ) async throws -> AppointmentRecords {
        try await records(
            for: Moment(
                clientID: visit.client.id, appointmentID: visit.appointment.id, startsAt: visit.appointment.startsAt
            ),
            appointments: appointments, now: now, list: list
        )
    }

    /// A client's visit at a moment. Without a booking it is a visit she registers with no appointment.
    struct Moment {
        let clientID: UUID
        var appointmentID: UUID?
        let startsAt: Date
    }

    func records(
        for moment: Moment, appointments: [Appointment], now: Date, list: ([String]) -> String
    ) async throws -> AppointmentRecords {
        let records = try await repository.records(for: moment.clientID)
        var corrections: [RecordCorrection] = []
        for record in records where !record.isDraft {
            corrections += try await repository.corrections(for: record.id)
        }
        return AppointmentRecords.make(
            appointmentID: moment.appointmentID, startsAt: moment.startsAt, records: records, corrections: corrections,
            appointments: appointments, photos: try await repository.photos(for: moment.clientID), now: now, list: list
        )
    }
}
