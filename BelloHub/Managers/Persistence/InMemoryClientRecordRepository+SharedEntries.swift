//
//  InMemoryClientRecordRepository+SharedEntries.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    func sharedEntries(namespace: String) -> [SharedEntry] {
        sharedEntriesByID.values.filter { $0.namespace == namespace }
    }

    nonisolated func sharedEntryChanges(namespace: String) -> AsyncStream<[SharedEntry]> {
        changes.stream { [self] in await sharedEntries(namespace: namespace) }
    }

    func save(_ entries: [SharedEntry]) {
        for entry in entries where entry.replaces(sharedEntriesByID[entry.id]) { sharedEntriesByID[entry.id] = entry }
        changes.notify()
    }

    func deleteSharedEntries(ids: [UUID]) {
        ids.forEach { sharedEntriesByID[$0] = nil }
        changes.notify()
    }
}
#endif
