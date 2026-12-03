//
//  FormPageRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormPageRules")
struct FormPageRulesTests {
    private func form(_ kinds: [FormQuestionKind]) -> PublicForm {
        PublicForm(CustomForm(
            title: "Form", questions: kinds.enumerated().map { makeQuestion($0.offset + 1, $0.element) },
            createdAt: formsNow
        ))
    }

    @Test("A text answer takes 1000, less when many full ones could not be sealed together")
    func textLimit() {
        #expect(FormPageRules.textLimit(form([.number])) == 1_000)
        #expect(FormPageRules.textLimit(form([.text, .text])) == 1_000)
        #expect(FormPageRules.textLimit(form(Array(repeating: .text, count: 20))) == 819)
    }

    @Test("Whole minutes, rounded up, never less than one")
    func minutes() {
        #expect(FormPageRules.minutes(for: form([.yesNo])) == 1)
        #expect(FormPageRules.minutes(for: form([.text, .number])) == 1, "exactly 60 seconds")
        #expect(FormPageRules.minutes(for: PublicForm(makeSkinForm())) == 2)
    }

    @Test("The limit never cuts a letter in half")
    func limited() {
        #expect(FormPageRules.limited("abc", to: 3) == "abc")
        #expect(FormPageRules.limited("ab\u{1F600}", to: 3) == "ab")
    }
}
