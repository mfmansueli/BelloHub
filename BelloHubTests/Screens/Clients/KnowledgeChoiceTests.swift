//
//  KnowledgeChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("KnowledgeChoice")
struct KnowledgeChoiceTests {
    @Test("Her saved words come first in her order, then the client's own, each once and trimmed")
    func options() {
        let options = KnowledgeChoice.options(
            saved: ["Latex", "Nickel", "  "], entries: [" latex ", "Lidocaína", "Nickel"]
        )
        #expect(options == ["Latex", "Nickel", "Lidocaína"])
    }

    @Test("An option is ticked when the client's list says it, whatever its case, accents or spaces")
    func chosen() {
        let chosen = KnowledgeChoice.chosen(
            among: ["Latex", "Nickel", "Lidocaína"], entries: ["LATEX ", "lidocaina"]
        )
        #expect(chosen == ["Latex", "Lidocaína"])
    }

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

    @Test("Nothing changed in the ticks leaves the list as it was")
    func unchanged() {
        let entries = ["Quiet room", "Fragrance-free"]
        let options = KnowledgeChoice.options(saved: ["Fragrance-free"], entries: entries)
        let chosen = KnowledgeChoice.chosen(among: options, entries: entries)
        #expect(KnowledgeChoice.applying(chosen, among: options, to: entries) == entries)
    }
}
