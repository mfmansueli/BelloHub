//
//  PaperTitleRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PaperTitleRules")
struct PaperTitleRulesTests {
    private func line(_ text: String, top: Double, height: Double = 0.02) -> PaperTextLine {
        PaperTextLine(text: text, top: top, height: height)
    }

    @Test("The tallest line in the top of the page is the title")
    func tallest() {
        let lines = [
            line("Clinic Bella · 11 5555-0000", top: 0.03),
            line("Microneedling consent", top: 0.1, height: 0.04),
            line("I, the undersigned, agree to the treatment described below.", top: 0.2)
        ]
        #expect(PaperTitleRules.title(from: lines) == "Microneedling consent")
    }

    @Test("At the same size the higher line wins; lines low on the page, long or with no words never do")
    func ties() {
        #expect(PaperTitleRules.title(from: [line("Second", top: 0.2), line("First", top: 0.1)]) == "First")
        #expect(PaperTitleRules.title(from: [line("Signature", top: 0.9, height: 0.1)]) == nil)
        #expect(PaperTitleRules.title(from: [line("12/05/2026", top: 0.1)]) == nil)
        #expect(PaperTitleRules.title(from: [line(String(repeating: "word ", count: 20), top: 0.1)]) == nil)
    }

    @Test("A title in capitals reads as a name, spaces and marks around it are cleaned")
    func cleaned() {
        #expect(PaperTitleRules.cleaned("  TERMO DE   CONSENTIMENTO: ") == "Termo de consentimento")
        #expect(PaperTitleRules.cleaned("Peeling consent") == "Peeling consent")
    }
}
