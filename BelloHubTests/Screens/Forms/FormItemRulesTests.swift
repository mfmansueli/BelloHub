//
//  FormItemRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// D225: the Add menus of the builder and of the import review stop at the server's caps.
@Suite("FormItemRules")
struct FormItemRulesTests {
    private func makeQuestions(_ count: Int, kind: FormQuestionKind = .text) -> [CustomFormQuestion] {
        (0..<count).map { CustomFormQuestion(text: "Item \($0)", kind: kind) }
    }

    @Test("Each item starts blank as its editor expects")
    func newItems() throws {
        let question = try #require(FormItemRules.newItem(.question, in: []))
        #expect(question.kind == .singleChoice && question.text.isEmpty)
        let section = try #require(FormItemRules.newItem(.section, in: []))
        #expect(section.kind == .section && section.section == FormSectionHeading() && !section.isRequired)
        let signature = try #require(FormItemRules.newItem(.signature, in: []))
        #expect(signature.kind == .signature && signature.isRequired)
        #expect(FormItemRules.newItem(.photos, in: [])?.kind == .photoRequest)
        #expect(FormItemRules.newItem(.files, in: [])?.kind == .fileRequest)
    }

    @Test("Two signatures at most, sixty sections, and questions up to the form's cap")
    func caps() {
        let two = makeQuestions(2, kind: .signature)
        #expect(FormItemRules.canAdd(.signature, to: Array(two.prefix(1))))
        #expect(!FormItemRules.canAdd(.signature, to: two) && FormItemRules.newItem(.signature, in: two) == nil)
        let sections = makeQuestions(CustomFormRules.maxSections, kind: .section)
        #expect(!FormItemRules.canAdd(.section, to: sections))
        #expect(FormItemRules.canAdd(.question, to: sections), "headings do not count as questions")
        let full = makeQuestions(CustomFormRules.maxQuestions)
        #expect(!FormItemRules.canAdd(.question, to: full) && !FormItemRules.canAdd(.signature, to: full))
        #expect(FormItemRules.canAdd(.section, to: full))
    }
}
