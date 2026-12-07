//
//  SwiftDataClientRecordRepository+SharedEntries.swift
//  BelloHub
//

import Foundation
import SwiftData

extension SwiftDataClientRecordRepository {
    func sharedEntries(namespace: String) throws -> [SharedEntry] {
        let raw = VaultKind.sharedEntry.rawValue
        let found = try modelContext.fetch(FetchDescriptor<VaultItem>(
            predicate: #Predicate { $0.kindRaw == raw && $0.textKey == namespace }
        ))
        return try values(SharedEntry.self, from: found)
    }

    nonisolated func sharedEntryChanges(namespace: String) -> AsyncStream<[SharedEntry]> {
        changes.stream { [self] in (try? await sharedEntries(namespace: namespace)) ?? [] }
    }

    func save(_ entries: [SharedEntry]) throws {
        for entry in entries {
            let stored = try item(kind: .sharedEntry, id: entry.id).flatMap { try? value(SharedEntry.self, from: $0) }
            guard entry.replaces(stored) else { continue }
            try upsert(entry, starter: entry.isCarriedOver)
        }
        try commit()
    }

    func deleteSharedEntries(ids: [UUID]) throws {
        for id in ids { try deleteEveryCopy(kind: .sharedEntry, id: id) }
        try commit()
    }
}
