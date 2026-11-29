//
//  VisitRemindersReader.swift
//  BelloHub
//

import Foundation

/// What she wrote to remember for each upcoming visit, read from the client's records with the same rule as Before you
/// start (`AppointmentRecords.rememberToday`: the "Remember next time" of her last finished visit before this one,
/// corrections applied), so the calendar's "Remember" mark and Before you start never disagree. The text stays on
/// the iPhone: it only feeds the visit block and its VoiceOver label.
@MainActor
struct VisitRemindersReader {
    let repository: any ClientRecordRepository

    /// The note of each visit that holds its time, by appointment id; visits with nothing to remember are left out.
    func notes(for visits: [Appointment], now: Date) async throws -> [UUID: String] {
        let upcoming = visits.filter { $0.status.holdsTime }
        var notes: [UUID: String] = [:]
        for (clientID, clientVisits) in Dictionary(grouping: upcoming, by: \.clientID) {
            try Task.checkCancellation()
            let records = try await repository.records(for: clientID)
            guard records.contains(where: { !$0.isDraft }) else { continue }
            var corrections: [RecordCorrection] = []
            for record in records where !record.isDraft {
                corrections += try await repository.corrections(for: record.id)
            }
            for visit in clientVisits {
                let note = AppointmentRecords.make(
                    appointmentID: visit.id, startsAt: visit.startsAt, records: records, corrections: corrections,
                    now: now, list: { $0.joined(separator: ", ") }
                ).rememberToday
                if let note { notes[visit.id] = note }
            }
        }
        return notes
    }
}
