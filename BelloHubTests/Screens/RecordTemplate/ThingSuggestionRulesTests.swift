//
//  ThingSuggestionRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// One list of suggestions per thing (D292): her words first, the profession's after until the list is hers, and the
/// write plan that turns the sheet's lists into her saved options.
@Suite("ThingSuggestionRules")
struct ThingSuggestionRulesTests {
    private func makeOption(_ name: String, position: Int, archived: Bool = false) -> SavedOption {
        var option = SavedOption(id: UUID(), context: .aftercare, name: name, createdAt: TestClock.now)
        option.position = position
        option.isArchived = archived
        return option
    }

    private func makeNew(_ name: String) -> SavedOption {
        SavedOption(id: UUID(), context: .aftercare, name: name, createdAt: TestClock.now)
    }

    @Test("Her words come first in her order, then the profession's words she has not saved or archived")
    func activeMergesProfessionWords() {
        let saved = [
            makeOption("Ice", position: 1), makeOption("SPF 50 daily", position: 0),
            makeOption("No sauna", position: 2, archived: true)
        ]
        let active = ThingSuggestionRules.active(
            saved: saved, professionWords: ["spf 50 daily", "No sauna", "Keep dry 24 h"], isOwned: false
        )
        #expect(active == ["SPF 50 daily", "Ice", "Keep dry 24 h"])
        #expect(ThingSuggestionRules.archived(saved: saved) == ["No sauna"])
    }

    @Test("Once the list is hers, the profession's words no longer come back")
    func ownedListIsHersOnly() {
        let saved = [makeOption("Ice", position: 0)]
        #expect(ThingSuggestionRules.active(saved: saved, professionWords: ["Keep dry"], isOwned: true) == ["Ice"])
    }

    @Test("The plan keeps ids of kept words, adds new ones, archives in order and deletes what is gone")
    func planWritesTheLists() {
        let ice = makeOption("Ice", position: 0)
        let sauna = makeOption("No sauna", position: 1)
        let gone = makeOption("Old", position: 2)
        let plan = ThingSuggestionRules.plan(
            .aftercare, saved: [ice, sauna, gone], active: ["New word", "ice"], archived: ["No sauna"],
            makeNew: makeNew
        )
        #expect(plan.delete == [gone.id])
        let byName = Dictionary(uniqueKeysWithValues: plan.save.map { ($0.name, $0) })
        #expect(byName["New word"]?.position == 0)
        #expect(byName["ice"]?.id == ice.id && byName["ice"]?.position == 1)
        #expect(byName["No sauna"]?.id == sauna.id && byName["No sauna"]?.isArchived == true)
    }

    @Test("Nothing changed means nothing to write")
    func planUnchanged() {
        let ice = makeOption("Ice", position: 0)
        let plan = ThingSuggestionRules.plan(.aftercare, saved: [ice], active: ["Ice"], archived: [], makeNew: makeNew)
        #expect(plan.save.isEmpty && plan.delete.isEmpty)
    }
}
