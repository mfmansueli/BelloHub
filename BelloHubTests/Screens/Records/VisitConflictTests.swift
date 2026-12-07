//
//  VisitConflictTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D209 on the visit screen: "Changed on two devices" shows what the other version says and keeps the one she chooses.
@MainActor
@Suite("Visit: changed on two devices", .serialized)
struct VisitConflictTests {
    private struct World {
        let repository: any ClientRecordRepository
        let model: VisitDetailViewModel
        let record: TreatmentRecord
    }

    private func makeWorld(createdAt: Date = TestClock.now) async throws -> World {
        let clock = MutableClock()
        let repository = InMemoryClientRecordRepository(clock: { clock.now })
        let vault = VaultService(repository: repository)
        let client = makeClient()
        try await repository.save(client)
        let record = TreatmentRecord(clientID: client.id, serviceName: "Glow", createdAt: createdAt, notes: "Peel 20%")
        try await repository.save(record)
        var other = record
        other.notes = "Peel 30%"
        other.aftercare = "SPF 50"
        await repository.insert(RecordConflict(id: UUID(), recordID: record.id, other: other, replacedAt: clock.now))
        let model = VisitDetailViewModel(
            recordID: record.id, vault: vault, profile: ProfileService(vault: vault), now: { clock.now }
        )
        await model.loadAsync()
        return World(repository: repository, model: model, record: record)
    }

    @Test("The card lists the other version's words; Use the other version takes them and the card goes")
    func useOther() async throws {
        let world = try await makeWorld()
        #expect(world.model.conflictDifferences.map(\.other) == ["Peel 30%", "SPF 50"])
        #expect(world.model.canUseOtherVersion)

        await world.model.useOtherVersionAsync()

        let stored = try #require(try await world.repository.record(id: world.record.id))
        #expect(stored.notes == "Peel 30%" && stored.aftercare == "SPF 50")
        #expect(world.model.conflict == nil)
        #expect(world.model.conflictDifferences.isEmpty)
    }

    @Test("Keep this version lets the other go and changes nothing")
    func keepThis() async throws {
        let world = try await makeWorld()
        await world.model.keepThisVersionAsync()
        #expect(try await world.repository.record(id: world.record.id)?.notes == "Peel 20%")
        #expect(try await world.repository.recordConflicts(for: world.record.id).isEmpty)
    }

    @Test("A locked visit only keeps this version: the other's words go in by a correction")
    func locked() async throws {
        let world = try await makeWorld(createdAt: TestClock.days(-3))
        #expect(!world.model.canUseOtherVersion)
        await world.model.useOtherVersionAsync()
        #expect(try await world.repository.record(id: world.record.id)?.notes == "Peel 20%")
        #expect(world.model.conflict != nil)
    }
}
