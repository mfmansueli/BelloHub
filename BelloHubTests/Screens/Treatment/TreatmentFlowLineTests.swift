//
//  TreatmentFlowLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the last visit offers, Repeat with its Undo, the return and the reaction, on the form's model (D163).
@MainActor
@Suite("TreatmentFlowViewModel (line)", .serialized)
struct TreatmentFlowLineTests {
    private func makeWorld(toasts: ToastProbe = ToastProbe()) async throws -> TreatmentFlowWorld {
        try await TreatmentFlowWorld.make(toasts: toasts, seed: { repository, client in
            // The form asks only the fields of her template, and a vault with no setup has none.
            try await repository.save(RecordTemplate(
                fields: [RecordFieldSetting(profession: .esthetician, key: "esthetician.technique", isOn: true)],
                intake: [], updatedAt: TestClock.now
            ))
            try await repository.save(TreatmentRecord(
                clientID: client.id, serviceName: "Peel", createdAt: TestClock.days(-30), result: .good,
                notes: "Old note", technique: "Light peel", productsUsed: ["Serum"]
            ))
        })
    }

    private func technique(_ model: TreatmentFlowViewModel) throws -> TreatmentFormField {
        try #require(model.fields.first { $0.role == .technique })
    }

    @Test("An empty field offers the last visit's answer, and only Use fills it")
    func lastTime() async throws {
        let model = try await makeWorld().model
        let field = try technique(model)
        #expect(model.lastTime(field) == "Light peel")
        #expect(model.draft.value(for: field.key).isEmpty)

        model.useLastTime(field)

        #expect(model.draft.value(for: field.key) == "Light peel")
        #expect(model.lastTime(field) == nil)
    }

    @Test("Her notes of another day are never offered")
    func notesNeverOffered() async throws {
        let model = try await makeWorld().model
        let notes = try #require(model.fields.first { $0.role == .notes })
        #expect(model.lastTime(notes) == nil)
    }

    @Test("Repeat fills the empty fields in one touch and marks them; Undo takes out only what it brought")
    func repeatAndUndo() async throws {
        let toasts = ToastProbe()
        let model = try await makeWorld(toasts: toasts).model
        let field = try technique(model)
        #expect(model.repeatCount > 0)

        model.repeatLast()

        #expect(model.draft.value(for: field.key) == "Light peel")
        #expect(model.extras.isRepeated(field.key, in: model.draft))
        #expect(model.repeatCount == 0)
        model.set("Deep peel", for: field.key)
        #expect(!model.extras.isRepeated(field.key, in: model.draft))

        toasts.tapAction()

        #expect(model.draft.value(for: field.key) == "Deep peel", "what she wrote since stays")
        #expect(model.extras.repeated.isEmpty)
    }

    @Test("Repeat never replaces what she wrote")
    func repeatKeepsHerWords() async throws {
        let model = try await makeWorld().model
        let field = try technique(model)
        model.set("Deep peel", for: field.key)
        model.repeatLast()
        #expect(model.draft.value(for: field.key) == "Deep peel")
    }

    @Test("No return fills the line; weeks and a day take it back")
    func returns() async throws {
        let model = try await makeWorld().model
        func isFilled() -> Bool {
            model.line(showsMore: false).entries.contains { $0.id == VisitLine.nextVisitID && $0.isFilled }
        }
        model.sayNoReturn()
        #expect(isFilled())
        #expect(model.nextSessionNote.isEmpty)
        model.setNextWeeks(3)
        #expect(!model.extras.saidNoReturn)
        #expect(model.chosenReturnWeeks == 3)
        model.setNextDay(TestClock.days(20))
        #expect(model.extras.returnDay == TestClock.days(20))
        #expect(model.chosenReturnWeeks == nil)
        #expect(isFilled())
    }

    @Test("A reaction with a severity is written as the visit's incident when the visit is saved, once")
    func reaction() async throws {
        let world = try await makeWorld()
        let model = world.model
        model.setResult(.reaction)
        model.set("Redness", for: TreatmentFormField.reactionKey)
        model.extras.severity = .mild
        await model.finalize()
        await model.saveReactionIncident()

        let incidents = try await world.repository.incidents(for: world.client.id)

        #expect(incidents.count == 1)
        #expect(incidents.first?.symptoms == "Redness")
        #expect(incidents.first?.recordID == model.recordID)
    }

    @Test("A reaction with no severity makes no incident")
    func reactionWithoutSeverity() async throws {
        let world = try await makeWorld()
        world.model.setResult(.reaction)
        await world.model.finalize()
        #expect(try await world.repository.incidents(for: world.client.id).isEmpty)
    }

    @Test("A new field from the form is for this service, with every kind to choose from")
    func newFieldRequest() async throws {
        let model = try await makeWorld().model
        #expect(model.newFieldRequest.place == .visit)
        #expect(model.newFieldRequest.showsServices)
        #expect(model.newFieldRequest.draft?.serviceIDs == model.service.map { [$0.id] } ?? [])
    }

    @Test("Only a field she made can be edited from the line")
    func editableFields() async throws {
        let model = try await makeWorld().model
        let notes = try #require(model.fields.first { $0.role == .notes })
        #expect(!model.canEditField(notes))
    }
}
