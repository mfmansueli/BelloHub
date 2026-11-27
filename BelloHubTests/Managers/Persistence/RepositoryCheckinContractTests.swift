//
//  RepositoryCheckinContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Repository contract: check-ins", .serialized)
struct RepositoryCheckinContractTests {
    private let fixture = ContractFixture()

    private func checkin(_ client: UUID, source: String, _ when: String) -> ClientCheckin {
        ClientCheckin(
            id: UUID(), clientID: client, appointmentID: nil, recordID: nil, sentAt: TestClock.date(when),
            photoID: nil, sourceID: source, feeling: .irritated, note: "Red"
        )
    }

    @Test("A client's check-ins come back newest first; the same message kept twice stays one",
          arguments: RepositoryFlavor.allCases)
    func newestFirstAndOnce(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: fixture.clock)
        let ana = makeClient(name: "Ana Costa")
        _ = try await repository.save(ana)
        let old = checkin(ana.id, source: "ck-1", "2026-09-01 10:00")
        let new = checkin(ana.id, source: "ck-2", "2026-10-01 10:00")
        for item in [old, new, checkin(ana.id, source: "ck-1", "2026-09-01 10:00")] { try await repository.save(item) }

        let found = try await repository.checkins(for: ana.id)

        #expect(found.map(\.id) == [new.id, old.id])
        #expect(found.first?.note == "Red")
    }

    @Test("Check-ins go with the client's data and move with a merge", arguments: RepositoryFlavor.allCases)
    func deleteAndMerge(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: fixture.clock)
        let ana = makeClient(name: "Ana Costa")
        let bia = makeClient(name: "Bia Lima")
        let carla = makeClient(name: "Carla Dias")
        for client in [ana, bia, carla] { _ = try await repository.save(client) }
        try await repository.save(checkin(ana.id, source: "ck-a", "2026-09-01 10:00"))
        try await repository.save(checkin(bia.id, source: "ck-b", "2026-09-02 10:00"))

        try await repository.deleteClient(id: ana.id)
        _ = try await repository.mergeClient(keeping: carla.id, merging: bia.id, takingFromMerged: [])

        #expect(try await repository.checkins(for: ana.id).isEmpty)
        #expect(try await repository.checkins(for: carla.id).map(\.sourceID) == ["ck-b"])
    }

    @Test("Open follow-ups list only the notes still asking for one, from their clear part (JOURNEY-14)",
          arguments: RepositoryFlavor.allCases)
    func openFollowUps(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: fixture.clock)
        let ana = makeClient(name: "Ana Costa")
        _ = try await repository.save(ana)
        let open = makeIncident(clientID: ana.id, occurredAt: fixture.clock.now)
        var closed = makeIncident(clientID: ana.id, occurredAt: fixture.clock.now)
        closed.needsFollowUp = false
        try await repository.save(open)
        try await repository.save(closed)

        let marks = try await repository.openFollowUps()

        #expect(marks == [IncidentFollowUpMark(open)])
        try await repository.setFollowUp(incidentID: open.id, needsFollowUp: false)
        #expect(try await repository.openFollowUps().isEmpty)
    }
}
