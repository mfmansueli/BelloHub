//
//  ClientCheckin.swift
//  BelloHub
//

import Foundation

/// What a client sent through the check-in page after a visit, kept in the client's record when she marks it handled
/// (CLI-01, FT-10). The server copy is deleted then; this is the one that stays, sealed in the vault with the rest of
/// the record. Her photo, when there was one, is a `Photo` of the visit (`photoID`).
struct ClientCheckin: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    var appointmentID: UUID?
    /// The record of the visit the check-in is about, when there is one.
    var recordID: UUID?
    /// When the client sent it.
    var sentAt: Date
    var photoID: UUID?
    /// The mailbox item it came from, so keeping the same check-in twice saves it once.
    var sourceID: String

    // Encrypted at rest.
    var feeling: CheckinFeeling
    var note: String?
}
