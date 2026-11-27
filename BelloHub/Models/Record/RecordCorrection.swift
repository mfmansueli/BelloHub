//
//  RecordCorrection.swift
//  BelloHub
//

import Foundation

/// A change to a locked record: who, when, what, why. Never deleted, never edited.
struct RecordCorrection: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var recordID: UUID
    var createdAt: Date
    /// Which field was corrected (`notes`, `aftercare`, ...), a key and not a label.
    var fieldKey: String

    // Encrypted at rest.
    var oldValue: String?
    var newValue: String?
    var reason: String?

    /// A visit-day correction's new day, kept in the clear like the record's own `performedAt`, so Home, Alerts, the
    /// reminders and the client list follow it without opening a sealed part (`RecordMark.applying`). Nil on every
    /// other field, and on visit-day corrections written before wave 5 (FT-03), which only the record's screens read.
    var visitDay: Date?
}
