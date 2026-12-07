//
//  FormOfficeAnswersTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her own block of a form, filled in on the client's answer (D214): which questions, what is kept, how two places
/// merge, and that the client's page never has them.
@Suite("FormOfficeAnswers")
struct FormOfficeAnswersTests {
    private let office = makeOfficeForm()

    @Test("Only the questions of her block are hers to fill, in the form's order; headings are not")
    func questions() {
        #expect(FormOfficeAnswers.questions(of: office).map(\.id) == [makeID(70), makeID(80), makeID(90)])
        #expect(FormOfficeAnswers.questions(of: makeSkinForm()).isEmpty)
    }

    @Test("Blank text and no choice are nothing; text is trimmed, and a choice keeps only the question's options")
    func kept() {
        let questions = FormOfficeAnswers.questions(of: office)
        let answers = FormOfficeAnswers.answers([
            makeID(90): .choices([makeID(91), makeID(999)]),
            makeID(70): .text("  Cheeks, mild  "),
            makeID(80): .choices([])
        ], questions: questions)
        #expect(answers == [
            FormAnswer(questionID: makeID(70), value: .text("Cheeks, mild")),
            FormAnswer(questionID: makeID(90), value: .choices([makeID(91)]))
        ])
        #expect(FormOfficeAnswers.answers([makeID(70): .text("   ")], questions: questions).isEmpty)
    }

    @Test("Filled in two places, each line she changed is kept; the client's answers never change")
    func merged() {
        let base = makeAnswer(reviewedAnswers, version: 3, reviewedAt: formsNow)
        var here = base
        here.officeAnswers = [FormAnswer(questionID: makeID(70), value: .text("Cheeks"))]
        var elsewhere = base
        elsewhere.officeAnswers = [FormAnswer(questionID: makeID(80), value: .choices([FormOption.yesID]))]
        let merged = FormReviewRules.merged(here, basedOn: base, over: elsewhere)
        #expect(Set(merged.officeAnswers ?? []) == Set((here.officeAnswers ?? []) + (elsewhere.officeAnswers ?? [])))
        #expect(merged.answers == reviewedAnswers)
        let cleared = FormReviewRules.reviewed(merged, note: "", decision: .historyOnly, now: formsNow, office: [])
        #expect(cleared.officeAnswers == nil)
        let untouched = FormReviewRules.reviewed(merged, note: "", decision: .historyOnly, now: formsNow)
        #expect(untouched.officeAnswers == merged.officeAnswers)
    }

    @Test("Her block never reaches the client's page, and what she writes is sealed in the vault")
    func staysPrivate() {
        let page = PublicForm(office)
        #expect(!page.questions.contains { [makeID(70), makeID(80), makeID(90)].contains($0.id) })
        #expect(FormResponse.sensitiveKeys.contains("officeAnswers"))
    }
}
