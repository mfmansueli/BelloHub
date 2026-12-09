//
//  FormImportUnusedRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// D225, F3c: a "Not used" line becomes a question where it stood on the paper; nothing is lost.
@Suite("FormImportUnusedRules")
struct FormImportUnusedRulesTests {
    private func makeItem(_ text: String, line: Int) -> FormImportQuestion {
        FormImportQuestion(question: CustomFormQuestion(text: text, kind: .yesNo), line: line, source: text)
    }

    @Test("A line becomes a text question with its words, without the blank and the label's colon")
    func item() {
        let line = FormImportLeftOut(line: 4, text: "Record number: ________", reason: .personalDetails)
        let made = FormImportUnusedRules.item(from: line)
        #expect(made.question.text == "Record number" && made.question.kind == .text)
        #expect(made.line == 4 && made.source == "Record number: ________" && !made.isAddition)
        let blank = FormImportUnusedRules.item(from: FormImportLeftOut(line: 5, text: "____", reason: .notAQuestion))
        #expect(blank.question.text == "____", "a line with no words keeps what it had")
    }

    @Test("It lands before the first item that comes later on the paper; added ones stay last")
    func order() {
        let added = FormImportUnusedRules.added(CustomFormQuestion(text: "Mine", kind: .text))
        let questions = [makeItem("First", line: 2), makeItem("Third", line: 9), added]
        let item = FormImportUnusedRules.item(from: FormImportLeftOut(line: 5, text: "Second", reason: .notAQuestion))
        #expect(FormImportUnusedRules.inserting(item, into: questions).map(\.question.text)
                == ["First", "Second", "Third", "Mine"])
        let last = FormImportUnusedRules.item(from: FormImportLeftOut(line: 99, text: "Late", reason: .notAQuestion))
        #expect(FormImportUnusedRules.inserting(last, into: questions).map(\.question.text)
                == ["First", "Third", "Late", "Mine"])
        #expect(FormImportWording.paperSource(added) == nil, "what she added has no paper snippet")
    }
}
