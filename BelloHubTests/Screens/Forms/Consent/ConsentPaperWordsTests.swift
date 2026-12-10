//
//  ConsentPaperWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// D226, F5c: the words Vision was unsure of, offered with its other readings; a fix changes only that word.
@Suite("ConsentPaperWords")
struct ConsentPaperWordsTests {
    private func makeLine(_ text: String, confidence: Double = 1, alternatives: [String] = []) -> FormLayout.Line {
        let frame = CGRect(x: 40, y: 40, width: 500, height: 11)
        return FormLayout.Line(
            text: text, frame: frame,
            runs: [FormLayout.Run(text: text, frame: frame, confidence: confidence, alternatives: alternatives)]
        )
    }

    @Test("In a line read with low confidence, a word another reading puts differently is to check")
    func uncertain() {
        let lines = [
            makeLine("The redness passes in a day."),
            makeLine("Some redness, or rednes, may stay.", confidence: 0.3,
                     alternatives: ["Some redness, or redness, may stay.", "Some redness, or rednes. may stay."])
        ]
        let words = ConsentPaperWords.uncertain(in: lines)
        #expect(words.count == 1)
        #expect(words.first?.word == "rednes" && words.first?.suggestions == ["redness"])
        #expect(words.first?.occurrence == 0)
        #expect(ConsentPaperWords.uncertain(in: [makeLine("Sure words.", alternatives: ["Sure wards."])]).isEmpty,
                "a line read with confidence is left alone")
        #expect(ConsentPaperWords.uncertain(in: [
            makeLine("Two words", confidence: 0.3, alternatives: ["Three words now"])
        ]).isEmpty, "a reading with other words cannot say which word changed")
    }

    @Test("The occurrence is counted in the text before it, so a repeated word is fixed where the paper had it")
    func occurrence() {
        let lines = [
            makeLine("I agree to tbe care and tbe risks.", confidence: 0.3,
                     alternatives: ["I agree to the care and tbe risks.", "I agree to tbe care and the risks."])
        ]
        let words = ConsentPaperWords.uncertain(in: lines)
        #expect(words.map(\.occurrence) == [0, 1] && words.allSatisfy { $0.suggestions == ["the"] })
        let text = "I agree to tbe care and tbe risks."
        let fixed = ConsentPaperWords.fixing(words[1], with: "the", in: text)
        #expect(fixed == "I agree to tbe care and the risks.")
        let shifted = ConsentPaperWords.shifted(words, afterFixing: words[0])
        #expect(shifted[1].occurrence == 0)
        #expect(ConsentPaperWords.fixing(shifted[1], with: "the", in: ConsentPaperWords.fixing(
            words[0], with: "the", in: text
        )) == "I agree to the care and the risks.")
    }

    @Test("A word stays to check until fixed, kept, or edited away; it is found only as a whole word")
    func pending() {
        let word = ConsentUncertainWord(id: 0, word: "rednes", suggestions: ["redness"], occurrence: 0)
        #expect(ConsentPaperWords.pending([word], in: "passing rednes.", settled: []) == [word])
        #expect(ConsentPaperWords.pending([word], in: "passing rednes.", settled: [0]).isEmpty)
        #expect(ConsentPaperWords.pending([word], in: "passing redness.", settled: []).isEmpty)
        #expect(ConsentPaperWords.ranges(of: "tbe", in: "tbe tbes atbe tbe").count == 2)
    }

    @Test("The words around it show where it is, cut to four on each side")
    func context() throws {
        let word = ConsentUncertainWord(id: 0, word: "rednes", suggestions: [], occurrence: 0)
        let text = "It may cause a short passing rednes on the skin for a day.\n\nNext paragraph."
        let around = try #require(ConsentPaperWords.context(of: word, in: text))
        #expect(around.before == "…cause a short passing ")
        #expect(around.after == " on the skin for…")
    }
}
