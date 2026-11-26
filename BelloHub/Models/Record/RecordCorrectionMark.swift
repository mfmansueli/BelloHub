//
//  RecordCorrectionMark.swift
//  BelloHub
//

import Foundation

/// What `RecordMark` needs from a correction: which record, when, which field and, for the visit day, the new day.
/// Decoded from a correction's clear JSON only (every key here is outside `RecordCorrection`'s sealed keys), so reading
/// marks never opens a sealed part.
struct RecordCorrectionMark: Equatable, Decodable, Sendable {
    let recordID: UUID
    let createdAt: Date
    let fieldKey: String
    let visitDay: Date?

    init(recordID: UUID, createdAt: Date, fieldKey: String, visitDay: Date?) {
        self.recordID = recordID
        self.createdAt = createdAt
        self.fieldKey = fieldKey
        self.visitDay = visitDay
    }

    init(_ correction: RecordCorrection) {
        self.init(
            recordID: correction.recordID, createdAt: correction.createdAt, fieldKey: correction.fieldKey,
            visitDay: correction.visitDay
        )
    }
}
