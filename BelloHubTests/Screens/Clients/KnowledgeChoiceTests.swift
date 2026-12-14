//
//  KnowledgeChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("KnowledgeChoice")
struct KnowledgeChoiceTests {
    @Test("Ticking adds at the end in the list's order; the entries already there keep their place")
    func ticking() {
        let result = KnowledgeChoice.applying(
            ["Latex", "Nickel", "Lidocaine"], among: ["Nickel", "Latex", "Lidocaine"], to: ["Latex"]
        )
        #expect(result == ["Latex", "Nickel", "Lidocaine"])
    }

    @Test("Unticking removes the entry; an entry the list does not show is never touched")
    func unticking() {
        let result = KnowledgeChoice.applying(["Nickel"], among: ["Latex", "Nickel"], to: ["Latex", "Nickel", "Dust"])
        #expect(result == ["Nickel", "Dust"])
    }

    @Test("A saved word deleted from the list leaves the client's list, whatever its case or accents")
    func removing() {
        #expect(KnowledgeChoice.removing("Látex", from: ["latex ", "Nickel"]) == ["Nickel"])
        #expect(KnowledgeChoice.removing("Dust", from: ["Latex"]) == ["Latex"])
    }

    @Test("A renamed saved word is renamed in its place; when the client already has the new word, the old one goes")
    func renaming() {
        #expect(KnowledgeChoice.renaming("Latx", to: "Latex", in: ["Nickel", "latx"]) == ["Nickel", "Latex"])
        #expect(KnowledgeChoice.renaming("Latx", to: "Latex", in: ["Latx", "Latex"]) == ["Latex"])
        #expect(KnowledgeChoice.renaming("latex", to: "Latex", in: ["latex"]) == ["Latex"])
    }

    @Test("Offered: her saved words, then the client's own, each once; an unticked own word stays (CV-SO4)")
    func offered() {
        let saved = ["Latex", "Nickel"]
        #expect(KnowledgeChoice.offered(saved: saved, opened: ["Fragrance", "latex"], current: []) == [
            "Latex", "Nickel", "Fragrance"
        ])
        #expect(KnowledgeChoice.offered(saved: saved, opened: [], current: ["Henna"]) == ["Latex", "Nickel", "Henna"])
        #expect(KnowledgeChoice.offered(saved: [], opened: ["Fragrance"], current: ["Fragrance ", "Henna"]) == [
            "Fragrance", "Henna"
        ])
    }
}
