//
//  CheckinKeeping.swift
//  BelloHub
//

import Foundation

/// How a client's check-in reaches the record (CLI-01, FT-10): the `ClientCheckin` the vault keeps, the photo of the
/// visit it carries, and the reaction note started from it. The time is the client's send time, never later than the
/// moment the server received it (the browser's clock is not trusted to move it forward). Pure.
enum CheckinKeeping {
    /// Where a kept check-in goes: the client, the visit it is about and its record, and the photo saved with it.
    struct Placement: Equatable, Sendable {
        let clientID: UUID
        var appointmentID: UUID?
        var recordID: UUID?
        var photoID: UUID?
    }

    /// When the client sent it, as the record says.
    static func sentAt(_ message: MailboxMessage) -> Date {
        min(message.submittedAt ?? message.receivedAt, message.receivedAt)
    }

    /// The visit's record, when the check-in names a visit that has one.
    static func recordID(appointmentID: UUID?, in records: [TreatmentRecord]) -> UUID? {
        guard let appointmentID else { return nil }
        return records.first { $0.appointmentID == appointmentID }?.id
    }

    /// The check-in as the record keeps it; nil for a message that is not a check-in.
    static func checkin(from message: MailboxMessage, placement: Placement, id: UUID) -> ClientCheckin? {
        guard case .checkin(let feeling, let note, _) = message.content else { return nil }
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        return ClientCheckin(
            id: id, clientID: placement.clientID, appointmentID: placement.appointmentID,
            recordID: placement.recordID, sentAt: sentAt(message), photoID: placement.photoID, sourceID: message.id,
            feeling: CheckinFeeling(rawValue: feeling) ?? .fallback, note: trimmed?.isEmpty == false ? trimmed : nil
        )
    }

    /// The client's photo as a photo of the visit: private to her, like every photo until a consent says otherwise.
    static func photo(id: UUID, clientID: UUID, recordID: UUID?, takenAt: Date) -> Photo {
        Photo(id: id, clientID: clientID, recordID: recordID, takenAt: takenAt, kind: .progress,
              visibility: .professionalOnly)
    }

    /// "Log a reaction" from a check-in: the client's words, one per line (the option tapped, then the note in
    /// quotes), dated when the client sent them.
    static func prefill(_ message: MailboxMessage, feelingText: (CheckinFeeling) -> String) -> IncidentPrefill? {
        guard case .checkin(let raw, let note, _) = message.content else { return nil }
        let feeling = CheckinFeeling(rawValue: raw) ?? .fallback
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let lines = [feelingText(feeling)] + (trimmed.isEmpty ? [] : ["“\(trimmed)”"])
        return IncidentPrefill(occurredAt: sentAt(message), notes: lines.joined(separator: "\n"))
    }
}
