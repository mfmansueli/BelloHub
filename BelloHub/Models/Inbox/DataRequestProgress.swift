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

    /// Where the deletion is (D74), for the card's line and for "Tell {name}".
    enum Deletion: Equatable, Sendable {
        /// Not deleted on this iPhone yet.
        case notDeleted
        /// Deleted here; a server deletion still waits in the outbound queue (offline, or the server away).
        case waiting
        /// Deleted here; the server refused a deletion for good, so it kept her data until she tries again.
        case failed
        /// Deleted here and on the server (or the server never had her).
        case confirmed
    }

    var exportedAt: Date?
    var deletedAt: Date?
    var toldAt: Date?
    /// D74: the `OutboundQueue` actions that tell the server to forget the client. Optional so a progress saved before
    /// D74 still reads (nil: nothing to wait for).
    var serverDeletionIDs: [UUID]?
    /// D74: those of `serverDeletionIDs` the server refused for good (learned from the queue's outcome), until she
    /// tries again. Optional so a progress saved before still reads (nil: none refused).
    var failedDeletionIDs: [UUID]?
    /// SEC-04: at the deletion the phone the client typed was her number on file, so "Tell {name}" can still use it
    /// once she is gone from the phone. Optional so a progress saved before still reads (nil: not known, no Tell).
    var typedPhoneOnFile: Bool?

    mutating func note(_ step: Step, at date: Date) {
        switch step {
        case .exported: exportedAt = date
        case .deleted: deletedAt = date
        case .told: toldAt = date
        }
    }

    /// She deleted the client on this iPhone; `serverActions` are the queued server deletions (none when the server
    /// never had her).
    mutating func noteDeletion(at date: Date, serverActions: [UUID], typedPhoneOnFile: Bool = false) {
        deletedAt = date
        self.typedPhoneOnFile = typedPhoneOnFile
        serverDeletionIDs = serverActions.isEmpty ? nil : serverActions
        failedDeletionIDs = nil
    }

    /// The server refused the queued deletion `actionID` for good. False when the action is not one of this request's.
    @discardableResult
    mutating func noteDeletionFailed(_ actionID: UUID) -> Bool {
        guard serverDeletionIDs?.contains(actionID) == true else { return false }
        var failed = failedDeletionIDs ?? []
        if !failed.contains(actionID) { failed.append(actionID) }
        failedDeletionIDs = failed
        return true
    }

    /// She tried again: `actionIDs` are back in the outbound queue (with the same ids), so they wait again.
    mutating func noteRetried(_ actionIDs: [UUID]) {
        let failed = (failedDeletionIDs ?? []).filter { !actionIDs.contains($0) }
        failedDeletionIDs = failed.isEmpty ? nil : failed
    }

    /// D74: where the deletion is, given the ids of the actions still in the outbound queue (`pending`). A refusal
    /// outweighs a wait: only she can fix it.
    func deletion(pending: Set<UUID>) -> Deletion {
        guard deletedAt != nil else { return .notDeleted }
        if !(failedDeletionIDs ?? []).isEmpty { return .failed }
        if let ids = serverDeletionIDs, ids.contains(where: pending.contains) { return .waiting }
        return .confirmed
    }

    /// D74: deleted on this iPhone, and the server deletion still waits in the outbound queue (`pending`: the ids of
    /// the actions not yet sent).
    func deletionWaits(pending: Set<UUID>) -> Bool {
        deletion(pending: pending) == .waiting
    }

    /// The client can be told: a copy once the export was opened; a deletion only once the server confirmed every part
    /// of it (D74), since "your data has been deleted" is not true while the server still has her.
    func canTell(isDeletion: Bool, pending: Set<UUID>) -> Bool {
        isDeletion ? deletion(pending: pending) == .confirmed : exportedAt != nil
    }
}
