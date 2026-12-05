//
//  RepositoryRecordContractTests+Booking.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

extension RepositoryRecordContractTests {
    @Test("With its booking a locked record gains a service and add-ons it did not have, and never another service",
          arguments: RepositoryFlavor.allCases)
    func lockedRecordGainsServiceAndAddOns(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try seeded(flavor)
        let bare = TreatmentRecord(clientID: client.id, serviceName: "", createdAt: clock.now)
        let named = TreatmentRecord(clientID: client.id, serviceID: UUID(), serviceName: "Peel", createdAt: clock.now)
        try await repository.save(bare)
        try await repository.save(named)
        clock.advance(by: 86_400 * 3)

        for record in [bare, named] {
            var linked = try #require(try await repository.record(id: record.id))
            linked.appointmentID = UUID()
            linked.serviceID = UUID()
            linked.serviceName = "Glow"
            linked.addOns = ["LED mask"]
            guard record.id == bare.id else {
                let replacing = linked
                await #expect(throws: VaultRepositoryError.recordLocked) { try await repository.save(replacing) }
                continue
            }
            try await repository.save(linked)
            let stored = try #require(try await repository.record(id: record.id))
            #expect(stored.serviceName == "Glow" && stored.addOns == ["LED mask"])
        }
    }
}
