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

    @Test("A form's summary counts its questions and says when it adds up points")
    func formSummary() {
        #expect(FormsWording.formSummary(makeSkinForm(), locale: english) == "5 questions · with points")
        var plain = makeSkinForm()
        plain.scoresPoints = false
        plain.questions = Array(plain.questions.prefix(1))
        #expect(FormsWording.formSummary(plain, locale: english) == "1 question")
    }

    @Test("A question's line names its type, that it is required and what it adds to")
    func questionSummary() throws {
        let form = makeSkinForm()
        let first = try #require(form.questions.first)
        #expect(FormsWording.questionSummary(first, in: form, locale: english) == "One choice · required · with points")
        let text = try #require(form.question(makeID(40)))
        #expect(FormsWording.questionSummary(text, in: form, locale: english) == "Free text")
        let both = twoIndicators()
        #expect(
            FormsWording.questionSummary(first, in: both, locale: english)
                == "One choice · required · adds to Total and Hydration"
        )
        var off = form
        off.scoresPoints = false
        #expect(FormsWording.questionSummary(first, in: off, locale: english) == "One choice · required")
    }

    @Test("Range headers show where each range starts and ends; the last is or more")
    func rangeBounds() throws {
        let ranges = makeRanges([0, 4, 8])
        #expect(try #require(FormsWording.rangeBounds(at: 0, in: ranges)).resolved(in: english) == "0–3 points")
        #expect(try #require(FormsWording.rangeBounds(at: 2, in: ranges)).resolved(in: english) == "8 or more points")
        #expect(FormsWording.rangeBounds(at: 3, in: ranges) == nil)
    }

    @Test("The comparison row says when only part of the questions is compared")
    func partialComparison() throws {
        func summary(_ form: CustomForm, version: Int) throws -> String {
            let comparison = try #require(FormReviewContent.make(
                response: makeAnswer(reviewedAnswers, version: version), form: form,
                previous: (makeAnswer(earlierAnswers), makeSkinForm()), words: reviewWords
            ).comparison)
            return FormsWording.comparisonSummary(comparison, locale: english)
        }
        let words = LocalizedStringResource("formReview.compare.partialRow").resolved(in: english)
        #expect(try summary(makeSkinFormV2(), version: 2).hasSuffix(" · \(words)"))
        #expect(try !summary(makeSkinForm(), version: 1).contains(words))
    }

    @Test("An indicator's line says what the answers can reach and how many ranges it has")
    func indicatorSummary() throws {
        let form = makeSkinForm()
        let total = try #require(form.indicators.first)
        #expect(FormsWording.indicatorSummary(total, in: form, locale: english) == "From 0 to 8 · 3 ranges")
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
