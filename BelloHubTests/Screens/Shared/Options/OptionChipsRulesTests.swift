//
//  OptionChipsRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("OptionChipsRules")
struct OptionChipsRulesTests {
    @Test("Single choice: a tap chooses, a tap on the chosen one clears")
    func single() {
        #expect(OptionChipsRules.tappedSingle("Dry", current: nil) == "Dry")
        #expect(OptionChipsRules.tappedSingle("Oily", current: "Dry") == "Oily")
        #expect(OptionChipsRules.tappedSingle("Dry", current: "Dry") == nil)
    }

    @Test("Multiple choice keeps the picker's order")
    func multipleOrder() {
        let order = ["Cheeks", "Forehead", "Chin"]
        let afterChin = OptionChipsRules.tappedMultiple("Chin", in: [], order: order)
        #expect(OptionChipsRules.tappedMultiple("Cheeks", in: afterChin, order: order) == ["Cheeks", "Chin"])
    }

    @Test("Multiple choice turns a chosen word off")
    func multipleOff() {
        let result = OptionChipsRules.tappedMultiple("Chin", in: ["Cheeks", "Chin"], order: ["Cheeks", "Chin"])
        #expect(result == ["Cheeks"])
    }

    @Test("A word no longer offered is kept at the end")
    func keepsOldWord() {
        let result = OptionChipsRules.tappedMultiple("Chin", in: ["Neck", "Cheeks"], order: ["Cheeks", "Chin"])
        #expect(result == ["Cheeks", "Chin", "Neck"])
    }
}
