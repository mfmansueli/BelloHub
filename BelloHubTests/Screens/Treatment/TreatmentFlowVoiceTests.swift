//
//  TreatmentFlowVoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("TreatmentFlowViewModel voice", .serialized)
struct TreatmentFlowVoiceTests {
    // MARK: - Voice path

    @Test("Voice listens, organizes and shows a review on Use; nothing is saved until Add to the record")
    func voicePathThroughReview() async throws {
        let voice = FakeVoiceCapture()
        let world = try await TreatmentFlowWorld.make(
            voice: voice, structuring: FakeRecordStructuring(draft: StructuredRecordDraft(
                values: ["notes": "Skin a little sensitive."], summary: nil
            ))
        )
        world.model.startListening()
        #expect(world.model.path == [.listening] && world.model.isListening)
        await Wait.untilMain { world.model.transcript == voice.transcript }
        await world.model.finishListening()
        await Wait.untilMain { world.model.path == [.review] }
        #expect(world.model.proposals.map(\.field.key) == [TreatmentFormField.notesKey])
        #expect(try await world.repository.records(for: world.client.id).isEmpty)
        #expect(world.model.proposals.allSatisfy { $0.decision == .accepted }, "every card starts on Use")
        #expect(world.model.canSaveReview)
        #expect(try await world.repository.records(for: world.client.id).isEmpty, "nothing before her tap")

        world.model.setUse(TreatmentFormField.notesKey, false)
        world.model.setUse(TreatmentFormField.notesKey, true)
        #expect(world.model.canSaveReview)
        await world.model.saveReview()
        #expect(world.model.path.isEmpty, "the kept answers go back to the form, to be read and finalized")
        let saved = try #require(world.model.savedRecord)
        #expect(saved.isDraft && saved.aiAssisted && saved.source == .voice)
        #expect(saved.notes == "Skin a little sensitive.")
    }

    @Test("When she drops every card the saved record is not marked as AI-assisted, or not saved at all")
    func droppingEverything() async throws {
        let world = try await TreatmentFlowWorld.make(
            voice: FakeVoiceCapture(),
            structuring: FakeRecordStructuring(draft: StructuredRecordDraft(values: ["notes": "x"], summary: nil))
        )
        world.model.startListening()
        await Wait.untilMain { !world.model.transcript.isEmpty }
        await world.model.finishListening()
        await Wait.untilMain { world.model.path == [.review] }
        world.model.setUse(TreatmentFormField.notesKey, false)
        #expect(world.model.nothingChecked)
        #expect(world.model.canSaveReview, "the button never dims (CV-DT7)")
        await world.model.saveReview()
        #expect(world.model.path.isEmpty, "Add to visit still goes back to the visit")
        #expect(world.model.savedRecord == nil)
        #expect(world.model.extras.dictatedKeys.isEmpty)
    }

    @Test("Nothing heard keeps her on Listening and listens again with the same button (CV-DT3)")
    func nothingHeardListensAgain() async throws {
        let voice = FakeVoiceCapture()
        voice.transcript = ""
        let world = try await TreatmentFlowWorld.make(voice: voice)
        world.model.startListening()
        await world.model.finishListening()
        #expect(world.model.path == [.listening])
        #expect(world.model.heardNothing && world.model.isListening)
        #expect(voice.startCount == 2)
    }

    @Test("What the dictation filled says so until she changes it (CV-DT9)")
    func dictatedMarks() async throws {
        let world = try await TreatmentFlowWorld.make(
            voice: FakeVoiceCapture(),
            structuring: FakeRecordStructuring(draft: StructuredRecordDraft(
                values: ["notes": "Skin a little sensitive."], summary: nil
            ))
        )
        world.model.startListening()
        await Wait.untilMain { !world.model.transcript.isEmpty }
        await world.model.finishListening()
        await Wait.untilMain { world.model.path == [.review] }
        await world.model.saveReview()
        #expect(world.model.extras.dictatedKeys == [TreatmentFormField.notesKey])
        // FD-84: the same words written back (a text field does it when it begins editing) are no change.
        world.model.set("Skin a little sensitive.", for: TreatmentFormField.notesKey)
        #expect(world.model.extras.dictatedKeys == [TreatmentFormField.notesKey])
        world.model.set("Mine now", for: TreatmentFormField.notesKey)
        #expect(world.model.extras.dictatedKeys.isEmpty)
    }

    @Test("Without structuring, her words open the form as notes and the record says it came from voice")
    func transcriptBecomesNotes() async throws {
        let voice = FakeVoiceCapture()
        let world = try await TreatmentFlowWorld.make(voice: voice)
        world.model.startListening()
        await Wait.untilMain { world.model.transcript == voice.transcript }
        await world.model.finishListening()
        #expect(world.model.path.isEmpty)
        #expect(world.model.draft.value(for: TreatmentFormField.notesKey) == voice.transcript)
        await world.model.finalize()
        #expect(world.model.savedRecord?.source == .voice)
        #expect(world.model.savedRecord?.aiAssisted == false)
    }

    @Test("A failing structuring keeps her words and offers the way out")
    func structuringFailure() async throws {
        let world = try await TreatmentFlowWorld.make(
            voice: FakeVoiceCapture(), structuring: FakeRecordStructuring(draft: nil)
        )
        world.model.startListening()
        await Wait.untilMain { !world.model.transcript.isEmpty }
        await world.model.finishListening()
        await Wait.untilMain { world.model.failure == .organize }
        world.model.cancelOrganizing()
        #expect(world.model.path.isEmpty)
        #expect(!world.model.draft.value(for: TreatmentFormField.notesKey).isEmpty)
    }

    @Test("Voice does not start when it is not available")
    func noVoiceWhenUnavailable() async throws {
        let voice = FakeVoiceCapture()
        voice.availabilityAnswer = .permissionDenied
        let world = try await TreatmentFlowWorld.make(voice: voice)
        world.model.startListening()
        #expect(world.model.path.isEmpty && voice.startCount == 0)
    }
}
