//
//  VisitReactionFieldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitFormSections.showsReaction")
struct VisitReactionFieldTests {
    @Test("Asked after Reaction, or when it already has words")
    func shows() {
        #expect(VisitFormSections.showsReaction(result: .reaction, value: ""))
        #expect(VisitFormSections.showsReaction(result: .good, value: "Redness"))
        #expect(!VisitFormSections.showsReaction(result: .good, value: "  "))
        #expect(!VisitFormSections.showsReaction(result: nil, value: ""))
    }
}
