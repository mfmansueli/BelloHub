//
//  TreatmentFlowFinalizeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("TreatmentFlowViewModel finalize", .serialized)
struct TreatmentFlowFinalizeTests {
    @Test("Finalize tapped while a draft save still writes waits for it, and the record ends finalized")
    func finalizeDuringDraftSave() async throws {
        let world = try await TreatmentFlowWorld.make()
        world.model.set("x", for: TreatmentFormField.notesKey)
        let draftSave = Task { await world.model.autosaveNow() }
        await Task.yield()

        await world.model.finalize()
        await draftSave.value

        #expect(world.model.isFinalized)
        #expect(world.model.path == [.saved])
        let id = try #require(world.model.savedRecord?.id)
        let stored = try #require(try await world.repository.record(id: id))
        #expect(!stored.isDraft)
    }
}
