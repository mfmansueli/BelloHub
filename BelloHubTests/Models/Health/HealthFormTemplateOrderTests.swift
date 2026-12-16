//
//  HealthFormTemplateOrderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D364: the health form asks its questions in her order, the app's and hers mixed; a move is the next version, and a
/// question switched back on returns to its place.
@Suite("HealthFormTemplateRules order (D364)")
struct HealthFormTemplateOrderTests {
    private let catalog = makeHealthCatalog()

    @Test("D364: putting the same questions in another order is the next version, in her order")
    func reorderIsNewVersion() {
        let current = makeHealthTemplate(version: 2)
        let edited = HealthFormTemplateRules.edited(
            current, asking: ["notes", "pregnancy", "medication", "allergies"], reviewEveryMonths: 12,
            in: catalog, now: TestClock.now
        )
        #expect(edited.version == 3)
        #expect(edited.allQuestionKeys == ["notes", "pregnancy", "medication", "allergies"])
        #expect(current.allQuestionKeys == ["allergies", "medication", "pregnancy", "notes"])
    }

    @Test("D364: her questions sit among the app's where she put them; one the list does not place comes last")
    func ownMixedIn() {
        let keloids = HealthOwnQuestion(key: "own.k", prompt: "Keloids?", kind: .yesNo)
        let skin = HealthOwnQuestion(key: "own.s", prompt: "Skin type?", kind: .text)
        let current = makeHealthTemplate(keys: ["allergies", "medication"])
        let edited = HealthFormTemplateRules.edited(
            current, asking: ["medication", "own.k", "allergies"], reviewEveryMonths: 12,
            ownQuestions: [keloids, skin], in: catalog, now: TestClock.now
        )
        #expect(edited.questionKeys == ["medication", "own.k", "allergies", "own.s"])
        #expect(edited.allQuestionKeys == ["medication", "own.k", "allergies", "own.s"])
        let deleted = HealthFormTemplateRules.edited(
            edited, asking: edited.allQuestionKeys, reviewEveryMonths: 12, ownQuestions: [skin], in: catalog,
            now: TestClock.now
        )
        #expect(deleted.allQuestionKeys == ["medication", "allergies", "own.s"])
        #expect(edited.allQuestionKeys.contains("own.k"), "the version answers were given on keeps her question")
    }

    @Test("A version stored before D364 asks the app's questions, then hers; an own key with no words is not asked")
    func allQuestionKeysOfOlderVersions() {
        let keloids = HealthOwnQuestion(key: "own.k", prompt: "Keloids?", kind: .yesNo)
        let older = HealthFormTemplate(
            version: 2, questionKeys: ["allergies", "notes"], reviewEveryMonths: 12, createdAt: TestClock.now,
            ownQuestions: [keloids]
        )
        #expect(older.allQuestionKeys == ["allergies", "notes", "own.k"])
        var orphan = older
        orphan.questionKeys = ["own.gone", "allergies"]
        #expect(orphan.allQuestionKeys == ["allergies", "own.k"])
    }

    @Test("A question switched back on returns to its place; one that was off when she opened the screen comes last")
    func askingAgain() {
        let opened = ["allergies", "medication", "pregnancy", "notes"]
        let withoutPregnancy = ["allergies", "medication", "notes"]
        #expect(HealthFormTemplateRules.askingAgain("pregnancy", in: withoutPregnancy, opened: opened) == opened)
        #expect(HealthFormTemplateRules.askingAgain("allergies", in: ["notes"], opened: opened)
                == ["allergies", "notes"])
        #expect(HealthFormTemplateRules.askingAgain("sunExposure", in: withoutPregnancy, opened: opened)
                == ["allergies", "medication", "notes", "sunExposure"])
        #expect(HealthFormTemplateRules.askingAgain("notes", in: opened, opened: opened) == opened)
    }
}
