//
//  FormResponseRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormResponseRules")
struct FormResponseRulesTests {
    private let form = makeSkinForm()

    @Test("Answers in the shape of their question are kept, trimmed")
    func keepsGoodAnswers() {
        let answers = makeAnswers([
            (10, choices(12)), (20, choices(21, 22)), (30, .choices([FormOption.yesID])),
            (40, .text("  New serum  ")), (50, .number(7.5)),
        ])
        let kept = FormResponseRules.kept(answers, for: form)
        #expect(kept.count == 5)
        #expect(kept.first { $0.questionID == makeID(40) }?.value == .text("New serum"))
        #expect(FormResponseRules.isComplete(kept, for: form))
    }

    @Test("Unknown questions, foreign options, two picks on a single choice and wrong kinds are dropped")
    func dropsWhatTheVersionDoesNotAsk() {
        let answers = makeAnswers([
            (99, .text("A question that is not there")),
            (10, choices(11, 12)),
            (20, choices(21, 77, 21)),
            (30, choices(11)),
            (40, .number(3)),
            (50, .number(.infinity)),
        ])
        let kept = FormResponseRules.kept(answers, for: form)
        #expect(kept == makeAnswers([(20, choices(21))]))
        #expect(!FormResponseRules.isComplete(kept, for: form))
    }

    @Test("A blank text is no answer, and a long one is cut, never refused")
    func textLimits() {
        let long = String(repeating: "a", count: FormResponseRules.textLimit + 50)
        let kept = FormResponseRules.kept(makeAnswers([(40, .text("   ")), (40, .text(long))]), for: form)
        #expect(kept.isEmpty, "the first answer to a question decides, and a blank one is dropped")
        let cut = FormResponseRules.kept(makeAnswers([(40, .text(long))]), for: form)
        #expect(cut.first?.value == .text(String(repeating: "a", count: FormResponseRules.textLimit)))
    }
}
