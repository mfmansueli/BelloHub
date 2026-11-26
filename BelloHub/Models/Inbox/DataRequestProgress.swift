//
//  DataRequestProgress.swift
//  BelloHub
//

import Foundation

/// How far she is with a client's data request (JOURNEY-01), so the card says what is done and what is next until she
/// marks it handled: the export opened, the data deleted, the chat with the client opened. Dates only, kept per user
/// by `MailboxService` (no name, no content).
struct DataRequestProgress: Codable, Equatable, Sendable {
    enum Step: String, Codable, Sendable {
        case exported
        case deleted
        case told
    }

    var exportedAt: Date?
    var deletedAt: Date?
    var toldAt: Date?

    /// Something was answered, so the client can be told.
    var canTell: Bool { exportedAt != nil || deletedAt != nil }

    mutating func note(_ step: Step, at date: Date) {
        switch step {
        case .exported: exportedAt = date
        case .deleted: deletedAt = date
        case .told: toldAt = date
        }
    }
}
