//
//  OnboardingSuggestionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnboardingSuggestions")
struct OnboardingSuggestionsTests {
    private let catalog = makeCatalog()

    @Test("No profession means no tags")
    func none() {
        #expect(OnboardingSuggestions.tags(for: [], in: catalog).isEmpty)
    }

    @Test("Tags of a profession she adds are preselected, and go with one she drops")
    func tags() {
        let added = OnboardingSuggestions.reconciledTagKeys(
            selected: ["est.vip"], previous: [.esthetician], current: [.esthetician, .hair], in: catalog
        )
        #expect(added == ["est.vip", "hair.blonde"])
        let removed = OnboardingSuggestions.reconciledTagKeys(
            selected: ["est.vip", "est.sensitive"], previous: [.esthetician], current: [], in: catalog
        )
        #expect(removed.isEmpty)
    }
}
