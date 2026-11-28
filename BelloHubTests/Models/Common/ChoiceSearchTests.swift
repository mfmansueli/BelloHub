//
//  ChoiceSearchTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ChoiceSearch")
struct ChoiceSearchTests {
    @Test("Search appears only once a list is long")
    func threshold() {
        #expect(!ChoiceSearch.showsSearch(optionCount: ChoiceSearch.threshold - 1))
        #expect(ChoiceSearch.showsSearch(optionCount: ChoiceSearch.threshold))
    }

    @Test("Every word must match a text, ignoring case and accents")
    func matching() {
        #expect(ChoiceSearch.matches(["Cílios fio a fio", "60 min"], query: "cilios"))
        #expect(ChoiceSearch.matches(["Brow lamination"], query: "BROW lam"))
        #expect(!ChoiceSearch.matches(["Brow lamination"], query: "brow tint"))
        #expect(ChoiceSearch.matches(["Anything"], query: "  "))
    }
}
