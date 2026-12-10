//
//  FormReviewContentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormReviewContent")
struct FormReviewContentTests {
    private let form = makeSkinForm()

    // MARK: - Answers

    @Test func everyQuestionIsListedInOrderWithTheClientsAnswerInWords() {
        let answers = reviewedAnswers + makeAnswers([(40, .text("  Started a vitamin C serum ")), (50, .number(2.5))])
        let content = FormReviewContent.make(
            response: makeAnswer(answers), form: form, previous: nil, words: reviewWords
        )
        #expect(content.answers.map(\.number) == [1, 2, 3, 4, 5])
        #expect(content.answers.map(\.answer) == [
            "Tight and flaky", "Forehead, Cheeks", "Yes", "Started a vitamin C serum", "2.5"
        ])
        #expect(content.answers.map(\.isOptional) == [false, true, false, true, true])
    }

    @Test("Imported forms: headings are not numbered, details follow the answer, a signature counts for its words only")
    func importedForm() {
        let declaration = "I declare that the information above is true."
        let imported = CustomForm(title: "Acne", questions: [
            CustomFormQuestion(id: makeID(1), text: "A. History", kind: .section, isRequired: false,
                               section: FormSectionHeading(level: 1)),
            CustomFormQuestion(id: makeID(2), text: "Family acne?", kind: .yesNo, options: [.yes, .no],
                               asksDetails: true),
            CustomFormQuestion(id: makeID(3), text: "Anything else?", kind: .singleChoice,
                               options: [FormOption(text: "A"), FormOption(text: "B")], asksDetails: true),
            CustomFormQuestion(id: makeID(4), text: declaration, kind: .signature),
            CustomFormQuestion(id: makeID(5), text: declaration + " (old words)", kind: .signature)
        ], createdAt: TestClock.now)
        let hash = ConsentTextHash.hash(of: declaration)
        let signature = FormSignatureAnswer(name: "Ana Lima", png: "iVBOR", textHash: hash)
        let content = FormReviewContent.make(response: makeAnswer([
            FormAnswer(questionID: makeID(2), value: .choices([FormOption.yesID]), details: " my mother "),
            FormAnswer(questionID: makeID(3), value: .choices([]), details: "not sure"),
            FormAnswer(questionID: makeID(4), value: .signature(signature)),
            FormAnswer(questionID: makeID(5), value: .signature(signature))
        ]), form: imported, previous: nil, words: reviewWords)
        #expect(content.answers.map(\.number) == [1, 2, 3, 4])
        #expect(content.answers.map(\.answer) == ["Yes · my mother", "not sure", "Ana Lima", nil])
    }

    @Test func aQuestionLeftEmptyHasNoAnswer() {
        let content = FormReviewContent.make(
            response: makeAnswer(makeAnswers([(40, .text("   ")), (20, .choices([makeID(999)]))])), form: form,
            previous: nil, words: reviewWords
        )
        #expect(content.answers.allSatisfy { $0.answer == nil })
    }

    // MARK: - Result by her rules

    @Test func theResultIsHerRangeWithThePointsTheMostAndTheAnswersThatCounted() throws {
        let content = FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: form, previous: nil, words: reviewWords
        )
        let result = try #require(content.results.first)
        #expect(content.results.count == 1)
        #expect(!content.showsIndicatorNames)
        #expect(result.points == 7)
        #expect(result.maxPoints == 8)
        #expect(result.rangeName == "R2")
        #expect(result.ranges.map(\.name) == ["R1", "R2", "R3"])
        #expect(result.ranges.map(\.lower) == [0, 4, 8])
        #expect(result.ranges.map(\.upper) == [3, 7, nil])
        #expect(result.counted.map(\.answer) == ["Tight and flaky", "Forehead, Cheeks", "Yes"])
        #expect(result.counted.map(\.points) == [2, 2, 3], "one row per question, its answers together")
        #expect(result.uncounted.isEmpty)
    }

    @Test func whatAddedNothingIsListedWithAnAnswerWorthZeroApartFromNoAnswer() throws {
        let content = FormReviewContent.make(
            response: makeAnswer(makeAnswers([(10, choices(12)), (30, .choices([FormOption.noID]))])), form: form,
            previous: nil, words: reviewWords
        )
        let result = try #require(content.results.first)
        #expect(result.counted.map(\.id) == [makeID(10)])
        #expect(result.uncounted.map(\.id) == [makeID(20), makeID(30)], "not the text or the number: they never count")
        #expect(result.uncounted.map(\.answer) == [nil, "No"])
    }

    @Test func herTextForTheRangeShowsOnlyWhenSheWroteOne() throws {
        var ranges = makeRanges([0, 4, 8])
        ranges[1].note = "  Start with facial hydration next visit. "
        ranges[0].name = ""
        let written = makeSkinForm(indicators: [FormIndicator(id: totalID, name: "Total", ranges: ranges)])
        let content = FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: written, previous: nil, words: reviewWords
        )
        let result = try #require(content.results.first)
        #expect(result.rangeNote == "Start with facial hydration next visit.")
        #expect(result.ranges.first?.name == "Range 1")
        let plain = FormReviewContent.make(
            response: makeAnswer(earlierAnswers), form: written, previous: nil, words: reviewWords
        )
        #expect(plain.results.first?.rangeNote == nil)
        #expect(plain.results.first?.rangeName == "Range 1")
    }

    @Test func aFormWithoutPointsHasNoResult() {
        var plain = form
        plain.scoresPoints = false
        let content = FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: plain, previous: nil, words: reviewWords
        )
        #expect(content.results.isEmpty)
    }

    @Test func severalIndicatorsEachSayTheirName() {
        let two = makeSkinForm(indicators: [
            FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 8])),
            FormIndicator(id: hydrationID, name: "Hydration", ranges: makeRanges([0, 2]))
        ])
        let content = FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: two, previous: nil, words: reviewWords
        )
        #expect(content.showsIndicatorNames)
        #expect(content.results.map(\.name) == ["Total", "Hydration"])
        #expect(content.results.map(\.points) == [7, 3])
    }

    // MARK: - Comparison

    @Test func theSameVersionComparesTheWholeForm() throws {
        let content = FormReviewContent.make(
            response: makeAnswer(reviewedAnswers),
            form: form, previous: (makeAnswer(earlierAnswers, reviewedAt: formsNow), form), words: reviewWords
        )
        let comparison = try #require(content.comparison)
        #expect(comparison.coversWholeForm)
        #expect(comparison.previousIsReviewed)
        let total = try #require(comparison.indicators.first)
        #expect(total.previousPoints == 2)
        #expect(total.points == 7)
        #expect(total.previousRange == "R1")
        #expect(total.range == "R2")
        #expect(total.wholeTotal == nil)
    }

    @Test func aNewerVersionComparesOnlyTheSharedQuestionsAndSaysTodaysTotal() throws {
        let current = makeAnswer(reviewedAnswers + makeAnswers([(60, choices(61))]), version: 2)
        let content = FormReviewContent.make(
            response: current, form: makeSkinFormV2(), previous: (makeAnswer(earlierAnswers), form),
            words: reviewWords
        )
        let comparison = try #require(content.comparison)
        #expect(!comparison.coversWholeForm)
        #expect(comparison.sharedCount == 5)
        #expect(comparison.questionCount == 6)
        #expect(comparison.version == 2)
        #expect(comparison.indicators.first?.points == 7)
        #expect(comparison.indicators.first?.wholeTotal == 9)
        #expect(comparison.rows.map(\.before) == ["A bit tight", "Cheeks", "No", nil, nil])
        #expect(comparison.rows.map(\.after) == ["Tight and flaky", "Forehead, Cheeks", "Yes", nil, nil])
        #expect(comparison.rows.map(\.isSame) == [false, false, false, true, true])
        #expect(comparison.changedRows.map(\.id) == [10, 20, 30].map(makeID))
        #expect(comparison.sameRows.map(\.id) == [40, 50].map(makeID))
    }

    @Test func correctedWordsOrAnotherOrderAreTheSameAnswer() throws {
        var corrected = form
        corrected.questions[0].options[1].text = "A little tight"
        let before = makeAnswers([(10, choices(12)), (20, choices(21, 22)), (30, .choices([FormOption.noID]))])
        let now = makeAnswers([(10, choices(12)), (20, choices(22, 21)), (30, .choices([FormOption.yesID]))])
        let comparison = try #require(FormReviewContent.make(
            response: makeAnswer(now), form: corrected, previous: (makeAnswer(before), form), words: reviewWords
        ).comparison)
        #expect(comparison.rows.first?.before != comparison.rows.first?.after, "each side keeps its own words")
        #expect(comparison.changedRows.map(\.id) == [makeID(30)])
        #expect(comparison.rows.prefix(3).map(\.answerReworded) == [true, false, false], "another order is no change")
    }

    @Test func aQuestionSheRewroteSaysHowItReadThen() throws {
        var rewritten = form
        rewritten.questions[0].text = "How does your skin feel today?"
        rewritten.questions[1].text = " Question "
        let comparison = try #require(FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: rewritten, previous: (makeAnswer(earlierAnswers), form),
            words: reviewWords
        ).comparison)
        #expect(comparison.rows.map(\.earlierQuestion) == ["Question", nil, nil, nil, nil], "spaces are no rewriting")
    }

    @Test func otherRangesThanBeforeAreSaid() throws {
        let moved = makeSkinForm(indicators: [FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 5, 8]))])
        func changed(_ previous: CustomForm) throws -> Bool {
            let comparison = try #require(FormReviewContent.make(
                response: makeAnswer(reviewedAnswers), form: form, previous: (makeAnswer(earlierAnswers), previous),
                words: reviewWords
            ).comparison)
            return try #require(comparison.indicators.first).rangesChanged
        }
        #expect(try changed(moved))
        #expect(try !changed(form))
    }

    @Test func questionsTakenOutAndAnAnswerLeftOutAreSaid() throws {
        var shorter = form
        shorter.questions.removeLast()
        let comparison = try #require(FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: shorter, previous: (makeAnswer(earlierAnswers), form),
            skipsMissingVersion: true, words: reviewWords
        ).comparison)
        #expect(comparison.removedCount == 1 && !comparison.hasNewQuestions)
        #expect(comparison.skipsMissingVersion)
    }
}
