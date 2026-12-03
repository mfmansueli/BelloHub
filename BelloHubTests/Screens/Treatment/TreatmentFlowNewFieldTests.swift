//
//  TreatmentFlowNewFieldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A field made without leaving the form (10I, 10J), and what is read at the top of the form (10H).
@MainActor
@Suite("TreatmentFlowViewModel (new field and About)", .serialized)
struct TreatmentFlowNewFieldTests {
    private func makeField(_ name: String) -> RecordFieldSetting {
        RecordFieldSetting(
            profession: .esthetician, key: RecordFieldSetting.customKeyPrefix + name, customName: name, isOn: true,
            kind: .text
        )
    }

    @Test("A field made from the form is in it at once, marked, and nothing she wrote is lost")
    func newField() async throws {
        let world = try await TreatmentFlowWorld.make()
        let written = try #require(world.model.fields.first { $0.input == .text })
        world.model.set("Light pressure", for: written.key)
        let field = makeField("Scalp")
        try await world.model.profile.saveTemplate(
            RecordTemplate(fields: (world.model.profile.template?.fields ?? []) + [field], intake: [],
                           updatedAt: TestClock.now)
        )

        world.model.fieldCreated(field)

        #expect(world.model.fields.contains { $0.key == field.key })
        #expect(world.model.newFieldKey == field.key)
        #expect(world.model.draft.value(for: field.key).isEmpty)
        #expect(world.model.draft.value(for: written.key) == "Light pressure")
    }

    @Test("Reading About the client again after it changed keeps the draft")
    func refreshKeepsTheDraft() async throws {
        let world = try await TreatmentFlowWorld.make()
        let written = try #require(world.model.fields.first { $0.input == .text })
        world.model.set("Light pressure", for: written.key)
        var changed = world.client
        changed.allergies = ["Latex"]
        _ = try await world.repository.save(changed)

        await world.model.refreshClientAsync()

        #expect(world.model.client?.allergies == ["Latex"])
        #expect(world.model.draft.value(for: written.key) == "Light pressure")
    }

    @Test("The last visit of the summary is the one before this, never the visit being written")
    func lastVisitIsThePreviousOne() async throws {
        let before = UUID()
        let world = try await TreatmentFlowWorld.make(seed: { repository, client in
            try await repository.save(TreatmentRecord(
                id: before, clientID: client.id, serviceName: "Peel", createdAt: TestClock.days(-20),
                performedAt: TestClock.days(-20), reaction: "Mild stinging"
            ))
        })
        await world.model.loadVisitsBefore()
        #expect(world.model.visitsBefore.previousVisit?.record.id == before)
    }
}
