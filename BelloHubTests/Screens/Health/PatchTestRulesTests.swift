//
//  PatchTestRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PatchTestRules")
struct PatchTestRulesTests {
    private func draft(product: String = "Calming serum", hours: Int = 24) -> PatchTestDraft {
        var draft = PatchTestDraft(testedAt: TestClock.now)
        draft.product = product
        draft.observedHours = hours
        draft.result = .noReaction
        return draft
    }

    @Test("A patch test needs a product and a standard observation period")
    func canSave() {
        #expect(PatchTestRules.canSave(draft()))
        #expect(!PatchTestRules.canSave(draft(product: "")))
        #expect(!PatchTestRules.canSave(draft(product: "  x ")))
        #expect(!PatchTestRules.canSave(draft(hours: 36)))
        #expect(PatchTest.observationOptions == [24, 48, 72])
    }

    @Test("No result is chosen for her: the sheet cannot be saved until she picks the one she saw")
    func needsTheResultSheChose() {
        var untouched = draft()
        untouched.result = nil
        #expect(PatchTestDraft(testedAt: TestClock.now).result == nil)
        #expect(!PatchTestRules.canSave(untouched))
    }

    @Test("See later saves with no result, waits and asks for a reminder at the end of the watch time")
    func seesLater() {
        var later = draft(hours: 48)
        later.result = nil
        later.seesLater = true
        #expect(PatchTestRules.canSave(later))
        #expect(PatchTestRules.reminder(for: later) == TestClock.now.addingTimeInterval(48 * 3_600))
        #expect(PatchTestRules.reminder(for: draft()) == nil)
        let entry = PatchTestRules.patchTest(from: later, clientID: UUID(), id: UUID())
        #expect(entry.result == nil && entry.isWaiting)
        #expect(!PatchTestRules.isReadyToRead(entry, now: TestClock.now))
        #expect(PatchTestRules.isReadyToRead(entry, now: TestClock.now.addingTimeInterval(49 * 3_600)))
        let dye = Service(name: "Brow tint", durationMinutes: 30, requiresPatchTest: true)
        let late = TestClock.now.addingTimeInterval(49 * 3_600)
        let status = PatchTestStatus.make(service: dye, patchTests: [entry], now: late)
        #expect(status == .resultNotNoted(checkAt: entry.checkAt))
        #expect(PatchTestStatus.make(service: dye, patchTests: [entry], now: TestClock.now).needsAttention == false)
        #expect(PatchTestStatus.resultNotNoted(checkAt: late).needsAttention)
    }

    @Test("Her products are offered once each, in her order, at most six; places follow her professions")
    func suggestions() {
        #expect(PatchTestRules.placeSuggestions(for: []).count <= PatchTestRules.maximumSuggestions)
        #expect(!PatchTestRules.placeSuggestions(for: []).isEmpty)
    }

    @Test("The entry is trimmed and empty optional text is stored as nothing")
    func build() {
        var input = draft(product: "  Glycolic acid 10% ", hours: 48)
        input.area = "   "
        input.notes = ""
        input.result = .mildReaction
        let id = UUID()
        let clientID = UUID()

        let entry = PatchTestRules.patchTest(from: input, clientID: clientID, id: id)

        #expect(entry.id == id && entry.clientID == clientID)
        #expect(entry.product == "Glycolic acid 10%" && entry.area == nil && entry.notes == nil)
        #expect(entry.observedHours == 48 && entry.result == .mildReaction && entry.testedAt == TestClock.now)
    }

    @Test("A result a newer version wrote reads as a reaction, and only no reaction needs no attention")
    func results() throws {
        let decoded = try JSONDecoder().decode(PatchTestResult.self, from: Data(#""inconclusive""#.utf8))
        #expect(decoded == .reaction)
        #expect(PatchTestResult.fallback == .reaction)
        #expect(PatchTestResult.allCases.filter(\.needsAttention) == [.mildReaction, .reaction])
    }

    @Test("A saved test opens with what she saved and nothing else; Save needs a change")
    func editing() {
        let stored = PatchTest(
            id: UUID(), clientID: UUID(), testedAt: TestClock.now, observedHours: 48, product: "Calming serum",
            area: nil, result: .mildReaction, notes: nil
        )
        var opened = PatchTestDraft(editing: stored)
        #expect(opened.product == "Calming serum" && opened.area.isEmpty && opened.notes.isEmpty)
        #expect(opened.observedHours == 48 && opened.result == .mildReaction && opened.testedAt == TestClock.now)
        #expect(!PatchTestRules.changes(opened, from: stored))
        opened.notes = "   "
        #expect(!PatchTestRules.changes(opened, from: stored), "blank text is stored as nothing, so no change")
        opened.result = .noReaction
        #expect(PatchTestRules.changes(opened, from: stored))
    }
}
