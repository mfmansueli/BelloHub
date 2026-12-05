//
//  FormTestRunTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Testing a form: the steps and rules of the client's page, the points of the real score, and nothing kept.
@Suite("FormTestRun")
struct FormTestRunTests {
    private let english = Locale(identifier: "en_US")

    private func started() -> FormTestRun {
        var run = FormTestRun(form: makeSkinForm())
        run.goOn(locale: english)
        return run
    }

    /// The three questions with answers to choose; the text question is next.
    private func answered() throws -> FormTestRun {
        var run = started()
        run.pick(makeID(13), in: try #require(run.question))
        run.goOn(locale: english)
        run.pick(makeID(21), in: try #require(run.question))
        run.pick(makeID(22), in: try #require(run.question))
        run.goOn(locale: english)
        run.pick(FormOption.yesID, in: try #require(run.question))
        run.goOn(locale: english)
        return run
    }

    private func atReview() throws -> FormTestRun {
        var run = try answered()
        run.goOn(locale: english)
        run.goOn(locale: english)
        return run
    }

    @Test("It opens on the introduction of what the client sees: the public form, with no points in it")
    func page() {
        var run = FormTestRun(form: makeSkinForm())
        #expect(run.page == PublicForm(makeSkinForm()))
        #expect(run.isFirst && run.question == nil)
        run.goOn(locale: english)
        #expect(!run.isFirst && run.question?.id == makeID(10))
        run.goBack()
        #expect(run.isFirst)
    }

    @Test("A required question stops until it is answered; an optional one goes on empty")
    func required() throws {
        var run = started()
        run.goOn(locale: english)
        #expect(run.problem == .required && run.index == 0)
        run.pick(makeID(12), in: try #require(run.question))
        #expect(run.problem == nil)
        run.goOn(locale: english)
        run.goOn(locale: english)
        #expect(run.index == 2, "the second question is optional")
    }

    @Test("Single keeps the last pick, multiple turns each on and off")
    func picking() throws {
        var run = started()
        let single = try #require(run.question)
        run.pick(makeID(11), in: single)
        run.pick(makeID(12), in: single)
        #expect(!run.isPicked(makeID(11), in: single) && run.isPicked(makeID(12), in: single))
        run.goOn(locale: english)
        let multiple = try #require(run.question)
        run.pick(makeID(21), in: multiple)
        run.pick(makeID(22), in: multiple)
        run.pick(makeID(21), in: multiple)
        #expect(run.isPicked(makeID(22), in: multiple) && !run.isPicked(makeID(21), in: multiple))
    }

    @Test("A number is checked as typed in her language, and words are refused", arguments: [
        ("2.5", "en_US", 2.5), ("2,5", "pt_BR", 2.5), ("-3", "en_US", -3)
    ])
    func number(typed: String, locale: String, value: Double) throws {
        let locale = Locale(identifier: locale)
        var run = try answered()
        run.goOn(locale: locale)
        let question = try #require(run.question)
        #expect(question.kind == .number)
        run.write("many", for: question)
        run.goOn(locale: locale)
        #expect(run.problem == .number && run.step == .question(4))
        run.write(typed, for: question)
        run.goOn(locale: locale)
        #expect(run.step == .review)
        #expect(run.answers(locale: locale).contains(FormAnswer(questionID: makeID(50), value: .number(value))))
    }

    @Test("What she types stops at the page's own limits")
    func limits() throws {
        var run = try answered()
        let text = try #require(run.question)
        run.write(String(repeating: "a", count: 1_200), for: text)
        #expect(run.text(of: text).count == 1_000)
        run.goOn(locale: english)
        let number = try #require(run.question)
        run.write(String(repeating: "1", count: 40), for: number)
        #expect(run.text(of: number).count == FormPageRules.numberLimit)
    }

    @Test("The answers are checked before the result, which is the real score with where each point came from")
    func result() throws {
        var run = try atReview()
        #expect(run.step == .review && !run.hasEnded)
        run.goOn(locale: english)
        #expect(run.hasEnded)
        let answers = run.answers(locale: english)
        let result = try #require(FormReviewContent.results(answers: answers, form: run.form, words: reviewWords).first)
        #expect(result.points == 7 && result.rangeName == "R2")
        #expect(result.counted.map(\.points) == [2, 2, 3])
    }

    @Test("Change on the check opens that question alone, and Continue or Back return to the check")
    func change() throws {
        var run = try atReview()
        run.change(0)
        #expect(run.step == .question(0))
        run.pick(makeID(12), in: try #require(run.question))
        run.goOn(locale: english)
        #expect(run.step == .review, "not the second question")
        run.change(1)
        run.goBack()
        #expect(run.step == .review)
        let first = try #require(run.page.questions.first)
        #expect(run.isPicked(makeID(12), in: first))
    }

    @Test("An answer that stops the send is opened from the check, saying why")
    func stopped() throws {
        var run = try atReview()
        run.change(4)
        run.write("many", for: try #require(run.question))
        run.goBack()
        run.goOn(locale: english)
        #expect(run.step == .question(4) && run.problem == .number)
    }

    @Test("From the result she goes back, changes an answer and sees the new result")
    func backFromTheResult() throws {
        var run = try atReview()
        run.goOn(locale: english)
        run.goBack()
        #expect(run.step == .review)
        run.change(2)
        run.pick(FormOption.noID, in: try #require(run.question))
        run.goOn(locale: english)
        run.goOn(locale: english)
        let results = FormReviewContent.results(
            answers: run.answers(locale: english), form: run.form, words: reviewWords
        )
        #expect(run.hasEnded && results.first?.points == 4)
    }

    @Test("Going back keeps the answers; starting again forgets them all")
    func backAndAgain() throws {
        var run = try answered()
        run.goBack()
        let shown = try #require(run.question)
        #expect(run.index == 2 && run.isPicked(FormOption.yesID, in: shown))
        run.restart()
        #expect(run == FormTestRun(form: makeSkinForm()))
        #expect(run.answers(locale: english).isEmpty)
    }

    @Test("A lock forgets the sample answers; an unlock changes nothing")
    func lock() throws {
        var run = try answered()
        let before = run
        run.lockChanged(isLocked: false)
        #expect(run == before)
        run.lockChanged(isLocked: true)
        #expect(run == FormTestRun(form: makeSkinForm()))
    }

    @Test("The end of the test names the ranges no answer reaches, and none on a form with no points")
    func unreached() {
        let english = Locale(identifier: "en")
        var form = makeSkinForm(indicators: [
            FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 900]))
        ])
        #expect(FormTestRun.unreachedRanges(of: form, locale: english) == ["R3"])
        form.scoresPoints = false
        #expect(FormTestRun.unreachedRanges(of: form, locale: english).isEmpty)
    }
}
