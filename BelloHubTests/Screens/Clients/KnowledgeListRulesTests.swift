//
//  KnowledgeListRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("KnowledgeListRules")
struct KnowledgeListRulesTests {
    @Test("An entry is trimmed and added at the end")
    func adds() {
        let result = KnowledgeListRules.adding("  Fragrance-free ", to: ["Quiet room"])

        #expect(result == .added(["Quiet room", "Fragrance-free"]))
    }

    @Test("Fixed entries are saved trimmed; an emptied one and a second that now says the same are dropped (CLI-17)")
    func normalized() {
        let fixed = KnowledgeListRules.normalized([" Fragrance-free ", "", "Quiet room", "quiet ROOM", "  "])
        #expect(fixed == ["Fragrance-free", "Quiet room"])
    }

    @Test("Spaces alone add nothing")
    func empty() {
        #expect(KnowledgeListRules.adding("   ", to: ["Quiet room"]) == .empty)
        #expect(KnowledgeListRules.adding("", to: []) == .empty)
    }

    @Test("An entry the list already says is not repeated, whatever its case or accents")
    func duplicates() {
        #expect(KnowledgeListRules.adding("quiet ROOM", to: ["Quiet room"]) == .duplicate)
        #expect(KnowledgeListRules.adding("Pressão leve", to: ["pressao leve"]) == .duplicate)
    }
}
