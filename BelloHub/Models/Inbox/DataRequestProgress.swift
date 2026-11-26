//
//  DataRequestProgress.swift
//  BelloHub
//

import Foundation

/// How far she is with a client's data request (JOURNEY-01), so the card says what is done and what is next until she
/// marks it handled: the export opened, the data deleted, the chat with the client opened. Dates and the ids of the
/// queued server deletions only, kept per user by `MailboxService` (no name, no content).
struct DataRequestProgress: Codable, Equatable, Sendable {
    enum Step: String, Codable, Sendable {
        case exported
        case deleted
        case told
    }

    var exportedAt: Date?
    var deletedAt: Date?
    var toldAt: Date?
    /// D74: the `OutboundQueue` actions that tell the server to forget the client. Optional so a progress saved before
    /// D74 still reads (nil: nothing to wait for).
    var serverDeletionIDs: [UUID]?

    mutating func note(_ step: Step, at date: Date) {
        switch step {
        case .exported: exportedAt = date
        case .deleted: deletedAt = date
        case .told: toldAt = date
        }
    }

    /// She deleted the client on this iPhone; `serverActions` are the queued server deletions (none when the server
    /// never had her).
    mutating func noteDeletion(at date: Date, serverActions: [UUID]) {
        deletedAt = date
        serverDeletionIDs = serverActions.isEmpty ? nil : serverActions
    }

    /// D74: deleted on this iPhone, and the server deletion still waits in the outbound queue (`pending`: the ids of
    /// the actions not yet sent).
    func deletionWaits(pending: Set<UUID>) -> Bool {
        guard deletedAt != nil, let ids = serverDeletionIDs else { return false }
        return ids.contains(where: pending.contains)
    }

    /// The client can be told: a copy once the export was opened; a deletion only once the server confirmed it (D74),
    /// since "your data has been deleted" is not true while the server still has her.
    func canTell(isDeletion: Bool, pending: Set<UUID>) -> Bool {
        isDeletion ? deletedAt != nil && !deletionWaits(pending: pending) : exportedAt != nil
    }
}
