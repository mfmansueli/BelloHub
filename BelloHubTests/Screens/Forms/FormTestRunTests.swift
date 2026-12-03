//
//  FormTestRunTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Testing a form: the questions the page would show, the same rules, the points of the real score, and nothing kept.
@Suite("FormTestRun")
struct FormTestRunTests {
    private let english = Locale(identifier: "en_US")

    private func answered() throws -> FormTestRun {
        var run = FormTestRun(form: makeSkinForm())
        run.pick(makeID(13), in: try #require(run.question))
        run.goOn(locale: english)
        run.pick(makeID(21), in: try #require(run.question))
        run.pick(makeID(22), in: try #require(run.question))
        run.goOn(locale: english)
        run.pick(FormOption.yesID, in: try #require(run.question))
        run.goOn(locale: english)
        return run
    }

    @Test("It shows what the client sees: the public form, with no points in it")
    func page() {
        let run = FormTestRun(form: makeSkinForm())
        #expect(run.page == PublicForm(makeSkinForm()))
        #expect(run.isFirst && run.question?.id == makeID(10))
    }

    @Test("A required question stops until it is answered; an optional one goes on empty")
    func required() throws {
        var run = FormTestRun(form: makeSkinForm())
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
        var run = FormTestRun(form: makeSkinForm())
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
        #expect(run.problem == .number && !run.hasEnded)
        run.write(typed, for: question)
        run.goOn(locale: locale)
        #expect(run.hasEnded)
        #expect(run.answers(locale: locale).contains(FormAnswer(questionID: makeID(50), value: .number(value))))
    }

    @Test("The result is the real score of those answers, with where each point came from")
    func result() throws {
        var run = try answered()
        run.goOn(locale: english)
        run.goOn(locale: english)
        #expect(run.hasEnded)
        let answers = run.answers(locale: english)
        let result = try #require(FormReviewContent.results(answers: answers, form: run.form, words: reviewWords).first)
        #expect(result.points == 7 && result.rangeName == "R2")
        #expect(result.counted.map(\.points) == [2, 2, 3])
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
}
