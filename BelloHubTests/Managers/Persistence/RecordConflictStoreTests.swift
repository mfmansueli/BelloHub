//
//  RecordConflictStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// D209 on a real store: two devices (two repositories with their own device id) over one synced store, as iCloud
/// leaves them once both changes arrived. A visit edited on both is never silently lost.
@Suite("Record conflicts in the vault", .serialized)
@MainActor
struct RecordConflictStoreTests {
    private let clock = MutableClock()

    private func makeDevices() throws -> (SwiftDataClientRecordRepository, SwiftDataClientRecordRepository) {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        let key = SymmetricKey(size: .bits256)
        let clock = self.clock
        func device(_ name: String) -> SwiftDataClientRecordRepository {
            SwiftDataClientRecordRepository(
                modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: key)),
                clock: { clock.now }, device: name
            )
        }
        return (device("iphone-15"), device("iphone-18"))
    }

    private func makeDraft() -> TreatmentRecord {
        TreatmentRecord(clientID: UUID(), serviceName: "Glow", createdAt: TestClock.now, status: .draft,
                        notes: "Started")
    }

    @Test("The second save over the other device's version keeps that version, sealed, for her to choose")
    func keepsBoth() async throws {
        let (first, second) = try makeDevices()
        let draft = makeDraft()
        try await first.save(draft)
        let id = draft.id
        let openedHere = try #require(try await first.record(id: id))
        let openedThere = try #require(try await second.record(id: id))

        var theirs = openedThere
        theirs.notes = "Peel 30%, 3 minutes"
        try await second.save(theirs)
        clock.advance(by: 30)
        var mine = openedHere
        mine.notes = "Peel 20%"
        try await first.save(mine)

        #expect(try await first.record(id: id)?.notes == "Peel 20%")
        let kept = try await first.recordConflicts(for: id)
        #expect(kept.map(\.other.notes) == ["Peel 30%, 3 minutes"])
        #expect(try await second.recordConflicts(for: id).count == 1, "both devices see it")
    }

    @Test("A draft saved as she goes on one device never makes a conflict")
    func autosave() async throws {
        let (first, _) = try makeDevices()
        var draft = makeDraft()
        try await first.save(draft)
        for words in ["Peel", "Peel 20%", "Peel 20%, 3 minutes"] {
            draft = try #require(try await first.record(id: draft.id))
            draft.notes = words
            try await first.save(draft)
        }
        #expect(try await first.recordConflicts(for: draft.id).isEmpty)
    }

    @Test("Deleting the draft deletes the version kept with it")
    func deletedWithTheDraft() async throws {
        let (first, second) = try makeDevices()
        let draft = makeDraft()
        try await first.save(draft)
        let opened = try #require(try await first.record(id: draft.id))
        var theirs = try #require(try await second.record(id: draft.id))
        theirs.notes = "Other"
        try await second.save(theirs)
        var mine = opened
        mine.notes = "Mine"
        try await first.save(mine)
        #expect(try await first.recordConflicts(for: draft.id).count == 1)

        try await first.deleteDraft(id: draft.id)

        #expect(try await first.recordConflicts(for: draft.id).isEmpty)
    }
}
