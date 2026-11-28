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

    @Test("A row is one of her saved words when a saved option has its name; a client's own word is not")
    func saved() {
        let latex = SavedOption(context: .allergy, name: "Latex", createdAt: TestClock.now)
        #expect(KnowledgeChoice.saved(" latex", in: [latex])?.id == latex.id)
        #expect(KnowledgeChoice.saved("Dust", in: [latex]) == nil)
    }

    @Test("Nothing changed in the ticks leaves the list as it was")
    func unchanged() {
        let entries = ["Quiet room", "Fragrance-free"]
        let options = KnowledgeChoice.options(saved: ["Fragrance-free"], entries: entries)
        let chosen = KnowledgeChoice.chosen(among: options, entries: entries)
        #expect(KnowledgeChoice.applying(chosen, among: options, to: entries) == entries)
    }
}
