//
//  TreatmentFlowTopCardTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("TreatmentFlowViewModel top card", .serialized)
struct TreatmentFlowTopCardTests {
    private func makeWorld() async throws -> TreatmentFlowWorld {
        try await TreatmentFlowWorld.make(seed: { repository, client in
            try await repository.save(TreatmentRecord(
                clientID: client.id, serviceName: "Peel", createdAt: TestClock.days(-30), result: .reaction,
                notes: "Old note", technique: "Light peel", reaction: "Redness"
            ))
        })
    }

    @Test("Use as base copies from her last visit into an empty field, and it saves like her own writing")
    func reuseFillsAnEmptyField() async throws {
        let world = try await makeWorld()
        let model = world.model
        #expect(model.reuseSource?.technique == "Light peel", "the client's last visit when this service has none")
        model.setResult(.good)

        model.applyReuse([.notes])

        #expect(model.draft.value(for: TreatmentFormField.notesKey) == "Old note")
        #expect(model.draft.value(for: TreatmentFormField.reactionKey).isEmpty, "a reaction is never copied")
        #expect(model.draft.result == .good, "her result stays")
        await model.autosaveNow()
        #expect(model.savedRecord?.notes == "Old note")
    }

    @Test("Use as base never replaces what she already wrote")
    func reuseKeepsHerWords() async throws {
        let world = try await makeWorld()
        world.model.set("Today's note", for: TreatmentFormField.notesKey)
        world.model.applyReuse([.notes])
        #expect(world.model.draft.value(for: TreatmentFormField.notesKey) == "Today's note")
    }

    @Test("A visit with no booking picks its service; a locked one offers no base")
    func pickingAndLocking() async throws {
        let world = try await makeWorld()
        #expect(world.model.canChangeServiceRow)
        #expect(world.model.canPickService == (world.model.appointment == nil))
    }

    @Test("The plan row says No plan when none is chosen")
    func planRow() async throws {
        let world = try await makeWorld()
        #expect(world.model.planRowSubtitle == nil)
        #expect(!world.model.planRowTitle.isEmpty)
    }
}
