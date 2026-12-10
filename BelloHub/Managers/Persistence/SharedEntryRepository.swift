//
//  SharedEntryRepository.swift
//  BelloHub
//

import Foundation

/// Her small shared values (`SharedEntry`, D210), one vault item each. Composed into `ClientRecordRepository`.
protocol SharedEntryRepository: Sendable {
    /// Every entry of one list, removals included.
    func sharedEntries(namespace: String) async throws -> [SharedEntry]
    /// The list now and again after every change to the vault (her other device's included).
    func sharedEntryChanges(namespace: String) -> AsyncStream<[SharedEntry]>
    /// Stores several entries together.
    func save(_ entries: [SharedEntry]) async throws
    /// Deletes entries that are no longer needed (expired), with every copy.
    func deleteSharedEntries(ids: [UUID]) async throws
}
