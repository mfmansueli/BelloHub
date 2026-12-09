//
//  FormImportKindRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// D225: the review opens on what the paper looks like, by rules, the same with or without Apple Intelligence.
@Suite("FormImportKindRules")
struct FormImportKindRulesTests {
    private func makeQuestion(_ text: String, kind: FormQuestionKind = .yesNo, line: Int) -> FormImportQuestion {
        FormImportQuestion(question: CustomFormQuestion(text: text, kind: kind), line: line, source: text)
    }

    private func makeDraft(questions: Int, paragraph: Int = 0, signature: Bool = false) -> FormImportDraft {
        var items = (0..<questions).map { makeQuestion("Question \($0)?", line: $0 + 1) }
        if signature { items.append(makeQuestion("I agree to the treatment.", kind: .signature, line: 90)) }
        let text = String(repeating: "I declare I was told about the treatment. ", count: paragraph)
        let leftOut = paragraph > 0 ? [FormImportLeftOut(line: 50, text: text, reason: .notAQuestion)] : []
        return FormImportDraft(title: nil, questions: items, leftOut: leftOut)
    }

    private func makeHealth(matches: Int) -> FormHealthImport {
        FormHealthImport(
            matches: (0..<matches).map { FormHealthImport.Match(key: "key\($0)", line: $0 + 1, source: "") },
            own: [], leftOut: []
        )
    }

    @Test("Mostly text with at most one question is a consent, only where the consent editor takes it")
    func consent() {
        let paper = makeDraft(questions: 1, paragraph: 8, signature: true)
        #expect(FormImportKindRules.suggested(draft: paper, health: nil, allowsConsent: true) == .consent)
        #expect(FormImportKindRules.suggested(draft: paper, health: nil, allowsConsent: false) == .questions)
        let short = makeDraft(questions: 0, paragraph: 2)
        #expect(FormImportKindRules.suggested(draft: short, health: nil, allowsConsent: true) == .questions,
                "a few lines of text are not a consent")
        let asks = makeDraft(questions: 3, paragraph: 8)
        #expect(FormImportKindRules.suggested(draft: asks, health: nil, allowsConsent: true) == .questions)
    }

    @Test("A paper whose questions the health form mostly has is the health form")
    func health() {
        let paper = makeDraft(questions: 6)
        #expect(FormImportKindRules.suggested(draft: paper, health: makeHealth(matches: 3), allowsConsent: true)
                == .health)
        #expect(FormImportKindRules.suggested(draft: paper, health: makeHealth(matches: 2), allowsConsent: true)
                == .questions, "two matches are not enough")
        let long = makeDraft(questions: 12)
        #expect(FormImportKindRules.suggested(draft: long, health: makeHealth(matches: 4), allowsConsent: true)
                == .questions, "four of twelve is her own form with a few health questions")
    }

    @Test("Signatures and headings are not counted as questions; the signed words count as text")
    func counting() {
        var paper = makeDraft(questions: 1, signature: true)
        paper.questions.append(makeQuestion("ABOUT YOU", kind: .section, line: 0))
        #expect(FormImportKindRules.askedCount(paper) == 1)
        #expect(FormImportKindRules.textLength(paper) == "I agree to the treatment.".count)
    }
}
