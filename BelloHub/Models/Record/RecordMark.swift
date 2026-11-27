//
//  RecordMark.swift
//  BelloHub
//

import Foundation

/// What Home and Alerts need to know about a record without its clinical content: whose it is, the appointment it
/// belongs to, whether it is still a draft and the service name for the line. Built on the iPhone from the vault and
/// never stored or sent anywhere. It decodes from a record's clear JSON only (every key here is outside
/// `TreatmentRecord`'s sensitive keys), so reading marks never opens a sealed part.
struct RecordMark: Identifiable, Equatable, Decodable, Sendable {
    let id: UUID
    let clientID: UUID
    let appointmentID: UUID?
    let serviceID: UUID?
    let serviceName: String
    let status: RecordStatus
    let createdAt: Date
    /// The day the visit happened when she noted one, with her latest visit-day correction applied once the repository
    /// read the marks (`applying`).
    private(set) var performedAt: Date?
    /// "Come back in N weeks" as she chose it on the record (clear, like the rest of the mark).
    let returnWeeks: Int?
    /// The treatment plan the visit counts for (clear, like the rest of the mark).
    let sessionPlanID: UUID?

    init(_ record: TreatmentRecord) {
        id = record.id
        clientID = record.clientID
        appointmentID = record.appointmentID
        serviceID = record.serviceID
        serviceName = record.serviceName
        status = record.status
        createdAt = record.createdAt
        performedAt = record.performedAt
        returnWeeks = record.returnWeeks
        sessionPlanID = record.sessionPlanID
    }

    private enum CodingKeys: String, CodingKey {
        case id, clientID, appointmentID, serviceID, serviceName, status, createdAt, performedAt, returnWeeks
        case sessionPlanID
    }

    /// The same defaults as `TreatmentRecord`: no status means a record from before drafts, final when written.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        clientID = try container.decode(UUID.self, forKey: .clientID)
        appointmentID = try container.decodeIfPresent(UUID.self, forKey: .appointmentID)
        serviceID = try container.decodeIfPresent(UUID.self, forKey: .serviceID)
        serviceName = try container.decodeIfPresent(String.self, forKey: .serviceName) ?? ""
        status = try container.decodeIfPresent(RecordStatus.self, forKey: .status) ?? .finalized
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        performedAt = try container.decodeIfPresent(Date.self, forKey: .performedAt)
        returnWeeks = try container.decodeIfPresent(Int.self, forKey: .returnWeeks)
        sessionPlanID = try container.decodeIfPresent(UUID.self, forKey: .sessionPlanID)
    }

    /// The marks with each record's latest visit-day correction applied (FT-03), the same rule as the record's own
    /// screens (`RecordCurrentValues.performedAt`): the latest correction of the day wins. A correction from before the
    /// day was kept in the clear (`visitDay` nil) is not seen here.
    static func applying(_ corrections: [RecordCorrectionMark], to marks: [RecordMark]) -> [RecordMark] {
        let days = corrections.filter { $0.fieldKey == RecordCurrentValues.performedAtKey && $0.visitDay != nil }
        guard !days.isEmpty else { return marks }
        let latest = Dictionary(grouping: days, by: \.recordID).compactMapValues { all in
            all.max { $0.createdAt < $1.createdAt }?.visitDay
        }
        return marks.map { mark in
            guard let day = latest[mark.id] else { return mark }
            var corrected = mark
            corrected.performedAt = day
            return corrected
        }
    }

    var isDraft: Bool { status == .draft }

    /// A finalized record with no booking: a walk-in, or an earlier visit written later.
    var isWalkInVisit: Bool { !isDraft && appointmentID == nil }

    /// When the visit happened, as far as the record says: its visit day, else the day it was written.
    var visitDate: Date { performedAt ?? createdAt }
}
