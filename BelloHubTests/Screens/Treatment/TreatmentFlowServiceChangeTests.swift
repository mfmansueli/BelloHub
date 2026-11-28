//
//  TreatmentFlowServiceChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete on the visit form's pushed service list (PICK-2), for a visit with no appointment.
@Suite("TreatmentFlowViewModel service changes")
@MainActor
struct TreatmentFlowServiceChangeTests {
    private let peelID = UUID()

    private func makeWorld() async throws -> TreatmentFlowWorld {
        let id = peelID
        return try await TreatmentFlowWorld.make(seed: { repository, _ in
            try await repository.save(Service(id: id, name: "Peel", durationMinutes: 30))
        })
    }

    @Test("A deleted service she had chosen goes back to the generic name")
    func deletedServiceIsDropped() async throws {
        let world = try await makeWorld()
        world.model.selectService(peelID)

        try await world.repository.deleteService(id: peelID)
        await world.model.servicesDidChange()

        #expect(world.model.service == nil && world.model.services.isEmpty)
    }

    @Test("A service changed in its editor is read again; one switched off stays the visit's")
    func editedService() async throws {
        let world = try await makeWorld()
        world.model.selectService(peelID)
        var peel = try #require(world.model.service)
        peel.name = "Deep peel"
        try await world.repository.save(peel)

        await world.model.servicesDidChange()
        #expect(world.model.service?.name == "Deep peel")

        peel.isActive = false
        try await world.repository.save(peel)
        await world.model.servicesDidChange()
        #expect(world.model.service?.id == peelID)
    }
}
