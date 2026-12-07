//
//  ClientFileRepository.swift
//  BelloHub
//

import Foundation

/// The files she keeps for a client that she did not make (D188 H2.5): brought in, or sent by the client through a
/// form link. Composed into `ClientRecordRepository`; they belong to the client, so they go with her data on deletion
/// and move with a merge.
protocol ClientFileRepository: Sendable {
    /// One client's files, newest first.
    func clientFiles(for clientID: UUID) async throws -> [ClientFile]
    /// Inserts or updates one file (her label, the day she opened it).
    func save(_ file: ClientFile) async throws
    /// Keeps a file that arrived from the sealed mailbox **once**: its id is the mailbox item's, so a retry after a
    /// failed acknowledgement changes nothing and returns false.
    @discardableResult
    func importClientFile(_ file: ClientFile) async throws -> Bool
    /// Removes one file. Deleting one that is gone is a no-op.
    func deleteClientFile(id: UUID) async throws
}
