//
//  TreatmentChoiceLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("TreatmentChoiceLayout")
struct TreatmentChoiceLayoutTests {
    @Test("Up to eight options open in place; after that the first eight and every chosen one")
    func inPlace() {
        let options = (1...12).map { "\($0)" }
        #expect(TreatmentChoiceLayout.inPlace(Array(options.prefix(8))) { _ in false } == Array(options.prefix(8)))
        #expect(TreatmentChoiceLayout.inPlace(options) { $0 == "11" } == Array(options.prefix(8)) + ["11"])
    }

    @Test("The list shows her options first, then a chosen one that is not among them, each once")
    func optionsIncludeChosen() {
        let options = TreatmentChoiceLayout.options(["Serum A", "Mask"], including: ["serum a", "Peel", "Peel "])
        #expect(options == ["Serum A", "Mask", "Peel"])
    }

    @Test("A chosen item checks its option whatever its letter case")
    func checkedIgnoresCase() {
        let checked = TreatmentChoiceLayout.checked(["Serum A", "Mask", "Peel"], current: ["serum a", "Peel"])
        #expect(checked == ["Serum A", "Peel"])
    }

    @Test("Checking keeps the picked ones in place and spelling, and adds the new one in the list's order")
    func choosingKeepsOrder() {
        let order = ["Cheeks", "Forehead", "Chin", "Neck"]
        let result = TreatmentChoiceLayout.choosing(
            ["Neck", "cheeks", "Forehead"], current: ["Neck", "cheeks"], order: order
        )
        #expect(result == ["Neck", "cheeks", "Forehead"])
    }

    @Test("Unchecking takes the item out; nothing checked leaves no answer")
    func choosingRemoves() {
        let order = ["Cheeks", "Forehead"]
        #expect(TreatmentChoiceLayout.choosing(["Forehead"], current: ["Cheeks", "Forehead"], order: order)
            == ["Forehead"])
        #expect(TreatmentChoiceLayout.choosing([], current: ["Cheeks"], order: order).isEmpty)
    }
}
