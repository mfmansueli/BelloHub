//
//  FormScoringTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormScoring")
struct FormScoringTests {
    private let form = makeSkinForm()

    private func total(_ answers: [FormAnswer], on form: CustomForm? = nil) -> FormScore.Indicator? {
        FormScoring.score(form ?? self.form, answers: answers).indicator(totalID)
    }

    // MARK: - What can be added up

    @Test("Every total the answers can give, with none of an optional question")
    func possiblePoints() {
        #expect(FormScoring.possiblePoints(for: totalID, in: form.questions) == Set(0...8))
        #expect(FormScoring.possiblePoints(for: hydrationID, in: form.questions) == [0, 1, 2, 3])
        let yesNo = form.questions.filter { $0.kind == .yesNo }
        #expect(FormScoring.possiblePoints(for: totalID, in: yesNo) == [0, 3])
        #expect(FormScoring.possiblePoints(for: totalID, in: form.questions, limit: 2) == nil, "too many to tell")
    }

    // MARK: - Score

    @Test("A single choice counts its answer's value; a multiple choice counts every picked answer")
    func choiceKinds() {
        let answers = makeAnswers([(10, choices(13)), (20, choices(21, 22)), (30, .choices([FormOption.yesID]))])
        #expect(total(answers)?.points == 2 + 2 + 3)
    }

    @Test("Text and number answers never count")
    func textAndNumber() {
        let answers = makeAnswers([(40, .text("A new serum")), (50, .number(8))])
        #expect(total(answers)?.points == 0)
    }

    @Test("An answer id the version does not know counts nothing, and a mismatched kind counts nothing")
    func unknownAnswers() {
        let answers = makeAnswers([(10, choices(99)), (20, .text("Cheeks")), (77, choices(12))])
        #expect(total(answers)?.points == 0)
    }

    @Test("A single choice sent with two answers counts only the first; a repeated pick counts once")
    func malformedPicks() {
        #expect(total(makeAnswers([(10, choices(13, 12))]))?.points == 2)
        #expect(total(makeAnswers([(20, choices(21, 21, 22))]))?.points == 2)
    }

    @Test("Each indicator is counted on its own values")
    func twoIndicators() {
        let indicators = [
            FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 8])),
            FormIndicator(id: hydrationID, name: "Hydration", ranges: makeRanges([0, 2]))
        ]
        let form = makeSkinForm(indicators: indicators)
        let score = FormScoring.score(form, answers: makeAnswers([(10, choices(13)), (20, choices(22))]))
        #expect(score.indicator(totalID)?.points == 3)
        #expect(score.indicator(hydrationID)?.points == 3)
        #expect(score.indicators.map(\.indicatorID) == [totalID, hydrationID])
    }

    @Test("A form without points has no result at all")
    func noPoints() {
        var form = makeSkinForm()
        form.scoresPoints = false
        #expect(FormScoring.score(form, answers: makeAnswers([(10, choices(13))])).indicators.isEmpty)
    }

    @Test("The answers that counted are listed in the form's order, without the ones worth zero")
    func counted() {
        let answers = makeAnswers([(20, choices(24, 21)), (10, choices(12))])
        let counted = total(answers)?.counted ?? []
        #expect(counted.map(\.optionID) == [makeID(12), makeID(21)])
        #expect(counted.map(\.points) == [1, 1])
    }

    @Test("Limiting to some questions counts only those")
    func onlySomeQuestions() {
        let answers = makeAnswers([(10, choices(13)), (30, .choices([FormOption.yesID]))])
        let score = FormScoring.score(form, answers: answers, questionIDs: [makeID(30)])
        #expect(score.indicator(totalID)?.points == 3)
        #expect(score.indicator(totalID)?.maxPoints == 3)
    }

    // MARK: - Max points

    @Test("The most an indicator can reach: the highest single answer plus every multiple answer")
    func maxPoints() {
        #expect(FormScoring.maxPoints(for: totalID, in: form.questions) == 2 + 3 + 3)
        #expect(FormScoring.maxPoints(for: hydrationID, in: form.questions) == 2 + 1)
        #expect(FormScoring.maxPoints(for: totalID, in: []) == 0)
    }

    // MARK: - Ranges

    @Test("Points land in the last range whose start they reach; the last range is 'or more'")
    func ranges() {
        let ranges = makeRanges([0, 4, 8])
        #expect(FormScoring.rangeIndex(for: 0, in: ranges) == 0)
        #expect(FormScoring.rangeIndex(for: 3, in: ranges) == 0)
        #expect(FormScoring.rangeIndex(for: 4, in: ranges) == 1)
        #expect(FormScoring.rangeIndex(for: 7, in: ranges) == 1)
        #expect(FormScoring.rangeIndex(for: 8, in: ranges) == 2)
        #expect(FormScoring.rangeIndex(for: 500, in: ranges) == 2)
        #expect(FormScoring.rangeIndex(for: 1, in: []) == nil)
    }

    @Test("Ranges saved out of order answer as if sorted")
    func unsortedRanges() {
        let ranges = [FormRange(start: 8, name: "High"), FormRange(start: 0, name: "Low"), FormRange(start: 4)]
        #expect(FormScoring.rangeIndex(for: 5, in: ranges) == 1)
        #expect(FormScoring.sortedRanges(ranges).map(\.start) == [0, 4, 8])
    }

    @Test("A range covers from its start to the next start minus one; the last has no upper bound")
    func bounds() {
        let ranges = makeRanges([0, 4, 8])
        #expect(FormScoring.bounds(ofRangeAt: 0, in: ranges)?.lower == 0)
        #expect(FormScoring.bounds(ofRangeAt: 0, in: ranges)?.upper == 3)
        #expect(FormScoring.bounds(ofRangeAt: 1, in: ranges)?.upper == 7)
        #expect(FormScoring.bounds(ofRangeAt: 2, in: ranges)?.lower == 8)
        #expect(FormScoring.bounds(ofRangeAt: 2, in: ranges)?.upper == nil)
        #expect(FormScoring.bounds(ofRangeAt: 3, in: ranges) == nil)
    }

    @Test("The score carries the range the points land in")
    func scoreRange() {
        let score = total(makeAnswers([(10, choices(13)), (30, .choices([FormOption.yesID]))]))
        #expect(score?.points == 5)
        #expect(score?.rangeIndex == 1)
        #expect(score?.range?.name == "R2")
        #expect(score?.maxPoints == 8)
    }

    // MARK: - Comparison

    @Test("Versions share a question with the same kind and values, even reworded")
    func sharedReworded() {
        var next = makeSkinForm(version: 2)
        next.questions[0].text = "How has your skin felt during the day?"
        #expect(FormScoring.sharedQuestionIDs(next, form) == form.questions.map(\.id))
    }

    @Test("A question added, retyped or revalued is not shared")
    func notShared() {
        var next = makeSkinForm(version: 2)
        next.questions.append(makeQuestion(60, options: [makeOption(61, "Normal"), makeOption(62, "Tight", total: 1)]))
        next.questions[1] = CustomFormRules.withKind(.singleChoice, next.questions[1])
        next.questions[1].kind = .singleChoice
        next.questions[0].options[1].setPoints(5, for: totalID)
        let shared = FormScoring.sharedQuestionIDs(next, form)
        #expect(shared == [makeID(30), makeID(40), makeID(50)])
    }

    @Test("A comparison counts only the shared questions and lists the answers that changed")
    func compare() throws {
        var next = makeSkinForm(version: 2)
        next.questions.append(makeQuestion(60, options: [makeOption(61, "Normal"), makeOption(62, "Burns", total: 9)]))
        let before = makeAnswers([(10, choices(12)), (20, choices(22, 21)), (40, .text("serum"))])
        let after = makeAnswers([(10, choices(13)), (20, choices(21, 22)), (40, .text(" serum ")), (60, choices(62))])
        let comparison = try #require(
            FormScoring.compare(current: next, answers: after, previous: form, previousAnswers: before)
        )
        #expect(comparison.indicators.first?.points == 4)
        #expect(comparison.indicators.first?.previousPoints == 3)
        #expect(comparison.indicators.first?.change == 1)
        #expect(comparison.indicators.first?.maxPoints == 8)
        #expect(comparison.changedQuestionIDs == [makeID(10)])
        #expect(comparison.coversWholeForm == false)
        #expect(!comparison.sharedQuestionIDs.contains(makeID(60)))
    }

    @Test("Two answers to the same version cover the whole form")
    func compareSameVersion() {
        let comparison = FormScoring.compare(
            current: form, answers: [], previous: form, previousAnswers: makeAnswers([(10, choices(12))])
        )
        #expect(comparison?.coversWholeForm == true)
        #expect(comparison?.changedQuestionIDs == [makeID(10)])
    }

    @Test("Nothing to compare across different forms or with no shared question")
    func compareNothing() {
        let other = CustomForm(formID: makeID(2), title: "Other", questions: form.questions, createdAt: formsNow)
        #expect(FormScoring.compare(current: other, answers: [], previous: form, previousAnswers: []) == nil)
        var next = makeSkinForm(version: 2)
        next.questions = [makeQuestion(70, .text)]
        #expect(FormScoring.compare(current: next, answers: [], previous: form, previousAnswers: []) == nil)
    }
}
