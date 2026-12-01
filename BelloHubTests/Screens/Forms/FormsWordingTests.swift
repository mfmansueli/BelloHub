//
//  FormsWordingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormsWording")
struct FormsWordingTests {
    private let english = Locale(identifier: "en")

    private func twoIndicators() -> CustomForm {
        makeSkinForm(indicators: [
            FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 8])),
            FormIndicator(id: hydrationID, name: "Hydration")
        ])
    }

    @Test("A form's summary counts its questions and says whether it adds up points")
    func formSummary() {
        #expect(FormsWording.formSummary(makeSkinForm(), locale: english) == "5 questions · with points")
        var plain = makeSkinForm()
        plain.scoresPoints = false
        plain.questions = Array(plain.questions.prefix(1))
        #expect(FormsWording.formSummary(plain, locale: english) == "1 question · no points")
    }

    @Test("A question's line names its type, whether it is required and what it adds to")
    func questionSummary() throws {
        let form = makeSkinForm()
        let first = try #require(form.questions.first)
        #expect(FormsWording.questionSummary(first, in: form, locale: english) == "One choice · Required · adds points")
        let text = try #require(form.question(makeID(40)))
        #expect(FormsWording.questionSummary(text, in: form, locale: english) == "Free text · Optional")
        let both = twoIndicators()
        #expect(
            FormsWording.questionSummary(first, in: both, locale: english)
                == "One choice · Required · adds to Total and Hydration"
        )
        var off = form
        off.scoresPoints = false
        #expect(FormsWording.questionSummary(first, in: off, locale: english) == "One choice · Required")
    }

    @Test("Range headers show where each range starts and ends; the last is or more")
    func rangeBounds() throws {
        let ranges = makeRanges([0, 4, 8])
        #expect(try #require(FormsWording.rangeBounds(at: 0, in: ranges)).resolved(in: english) == "0–3 points")
        #expect(try #require(FormsWording.rangeBounds(at: 2, in: ranges)).resolved(in: english) == "8 or more points")
        #expect(FormsWording.rangeBounds(at: 3, in: ranges) == nil)
    }

    @Test("An indicator's line lists its ranges and the most the answers can reach")
    func indicatorSummary() throws {
        let form = makeSkinForm()
        let total = try #require(form.indicators.first)
        #expect(FormsWording.indicatorSummary(total, in: form, locale: english) == "R1 · R2 · R3 · up to 8 pts")
        #expect(FormsWording.rangeName(FormRange(start: 4), at: 1, locale: english) == "Range 2")
    }

    @Test("Yes and No answers read in her language; other answers keep their words")
    func optionText() {
        #expect(FormsWording.optionText(id: FormOption.yesID, text: "", locale: english) == "Yes")
        #expect(FormsWording.optionText(id: FormOption.noID, text: "", locale: english) == "No")
        #expect(FormsWording.optionText(id: makeID(11), text: "Comfortable", locale: english) == "Comfortable")
        #expect(FormsWording.kinds.count == 5)
    }
}
