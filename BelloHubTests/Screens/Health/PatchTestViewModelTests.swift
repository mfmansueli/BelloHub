//
//  PatchTestViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("PatchTestViewModel")
struct PatchTestViewModelTests {
    private func makeModel(_ repository: FlakyHealthRepository, clientID: UUID) -> PatchTestViewModel {
        PatchTestViewModel(clientID: clientID, repository: repository, now: { TestClock.now }, makeID: { UUID() })
    }

    @Test("The sheet starts today, with 24 hours, on See later with its reminder and no result, and needs a product")
    func startsOnToday() {
        let model = makeModel(FlakyHealthRepository(), clientID: UUID())
        #expect(model.draft.testedAt == TestClock.now && model.draft.observedHours == 24)
        #expect(model.draft.result == nil && model.draft.choice == .later)
        #expect(model.reminderAt == TestClock.now.addingTimeInterval(24 * 3_600))
        #expect(!model.canSave && !model.hasChanges)
        model.draft.product = "Calming serum"
        #expect(model.canSave)
    }

    @Test("Saving stores the entry for the client with what was entered")
    func saves() async throws {
        let repository = FlakyHealthRepository()
        let clientID = UUID()
        let model = makeModel(repository, clientID: clientID)
        model.draft.product = "Glycolic acid 10%"
        model.draft.area = "Inner arm"
        model.draft.observedHours = 48
        model.draft.result = .mildReaction
        model.draft.notes = "A little redness"

        await model.saveAsync()

        #expect(model.didSave && model.errorMessage == nil)
        let stored = try #require(try await repository.patchTests(for: clientID).first)
        #expect(stored.product == "Glycolic acid 10%" && stored.area == "Inner arm" && stored.observedHours == 48)
        #expect(stored.result == .mildReaction && stored.notes == "A little redness")
    }

    @Test("A failed save shows the error, and the retry updates the same entry")
    func retry() async throws {
        let repository = FlakyHealthRepository()
        let clientID = UUID()
        let model = makeModel(repository, clientID: clientID)
        model.draft.product = "Serum"
        model.draft.result = .noReaction
        await repository.fail(.patchTest)

        await model.saveAsync()
        #expect(!model.didSave && model.errorMessage != nil)

        await repository.fail([])
        await model.saveAsync()
        #expect(model.didSave && model.errorMessage == nil)
        #expect(try await repository.patchTests(for: clientID).count == 1)
    }

    @Test("Opening a saved test changes that entry: the result read later, the date and a note")
    func editsASavedTest() async throws {
        let repository = FlakyHealthRepository()
        let clientID = UUID()
        let stored = PatchTest(
            id: UUID(), clientID: clientID, testedAt: TestClock.now, observedHours: 48, product: "Calming serum",
            area: "Inner arm", result: .mildReaction, notes: nil
        )
        try await repository.save(stored)
        let model = PatchTestViewModel(
            clientID: clientID, existing: stored, repository: repository, now: { TestClock.now }, makeID: { UUID() }
        )
        #expect(model.isEditing && model.draft.result == .mildReaction)
        #expect(!model.canSave, "nothing changed yet")

        model.draft.result = .noReaction
        model.draft.testedAt = TestClock.now.addingTimeInterval(-86_400)
        model.draft.notes = "Read after 48 hours"
        await model.saveAsync()

        #expect(model.didSave)
        let tests = try await repository.patchTests(for: clientID)
        #expect(tests.count == 1, "the same entry, not a second one")
        let saved = try #require(tests.first)
        #expect(saved.id == stored.id && saved.result == .noReaction && saved.notes == "Read after 48 hours")
        #expect(saved.testedAt == TestClock.now.addingTimeInterval(-86_400) && saved.area == "Inner arm")
    }

    // MARK: - Toasts and Close (toasts.md 2.4, C39 and C40)

    @Test("Close asks first once something was typed; a save says Saved")
    func changesAndSavedToast() async {
        let toasts = ToastRig()
        let model = PatchTestViewModel(
            clientID: UUID(), repository: FlakyHealthRepository(), toasts: toasts.service, now: { TestClock.now },
            makeID: { UUID() }
        )
        #expect(!model.hasChanges)
        model.draft.product = "Calming serum"
        model.draft.result = .noReaction
        #expect(model.hasChanges)

        await model.saveAsync()

        #expect(model.didSave && !model.hasChanges && toasts.message == "Saved")
    }
}
