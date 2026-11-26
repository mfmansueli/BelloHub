//
//  TreatmentFlowSaveBeforeLeavingTests.swift
//  BelloHubTests
//
//  Leaving for Settings (camera permission) saves first; Settings opens only after a save that happened.

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("TreatmentFlowViewModel save before leaving", .serialized)
struct TreatmentFlowSaveBeforeLeavingTests {
    @Test("Leaving for Settings saves first, and says no when a finalized record cannot be saved")
    func saveBeforeLeaving() async throws {
        let world = try await TreatmentFlowWorld.make()
        world.model.set("Skin a little sensitive.", for: TreatmentFormField.notesKey)
        #expect(await world.model.saveBeforeLeaving())
        #expect(try await world.repository.records(for: world.client.id).first?.isDraft == true)

        await world.model.finalize()
        world.model.set("", for: TreatmentFormField.notesKey)
        #expect(await world.model.saveBeforeLeaving() == false, "nothing left: the finalized record is not saved")
        #expect(world.model.showsValidation)
        #expect(try await world.repository.records(for: world.client.id).first?.notes == "Skin a little sensitive.")
    }
}
