//
//  FormAnswerLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormAnswerLine")
struct FormAnswerLineTests {
    private func makeLines(compared: Bool = true) -> [FormAnswerLine] {
        FormAnswerLine.make(FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: makeSkinForm(),
            previous: compared ? (makeAnswer(earlierAnswers), makeSkinForm()) : nil, words: reviewWords
        ))
    }

    @Test("Every question is on the line, in the form's order, with the points it added")
    func points() {
        let lines = makeLines()
        #expect(lines.map(\.id) == makeSkinForm().questions.map(\.id))
        #expect(lines.prefix(3).map(\.points) == [2, 2, 3])
    }

    @Test("Only a question whose answer changed counts as changed")
    func changed() {
        let lines = makeLines()
        let changed = FormAnswerLine.shown(lines, .changed)
        #expect(!changed.isEmpty && changed.allSatisfy { $0.compared?.isSame == false })
        #expect(FormAnswerLine.shown(lines, .all) == lines)
        #expect(FormAnswerLine.sameCount(lines) + changed.count == lines.compactMap(\.compared).count)
    }

    @Test("A first answer has nothing changed and nothing the same")
    func first() {
        let lines = makeLines(compared: false)
        #expect(FormAnswerLine.shown(lines, .changed).isEmpty && FormAnswerLine.sameCount(lines) == 0)
    }

    @Test("Always remember stands under the first answered question not kept yet, and stays when all are kept")
    func remember() {
        let lines = makeLines()
        let answered = lines.filter { $0.answer != nil }.map(\.id)
        #expect(FormAnswerLine.offersRemember(lines, kept: []) == answered.first)
        #expect(FormAnswerLine.offersRemember(lines, kept: [answered[0]]) == answered[1])
        #expect(FormAnswerLine.offersRemember(lines, kept: Set(answered)) == answered.first)
        #expect(FormAnswerLine.offersRemember([], kept: []) == nil)
    }

    @Test("With several scores no line says a number: one of them would say too little")
    func severalScores() {
        var form = makeSkinForm()
        form.indicators.append(FormIndicator(id: makeID(99), name: "Barrier", ranges: makeRanges([0, 4])))
        let lines = FormAnswerLine.make(FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: form, previous: nil, words: reviewWords
        ))
        #expect(lines.allSatisfy { $0.points == nil })
    }
}
