//
//  FormReviewSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The answer review's cards (FORMS-C, D133) in every snapshot cell (ComponentSnapshot): the result by her rules with
/// her range text and the answers that counted, the comparison with the previous answer on part of the form, and the
/// questions and answers, with long words and long answers.
@MainActor
@Suite("Form review snapshots")
struct FormReviewSnapshotTests {
    /// Version 2 adds question 60; version 1 is the same form without it.
    private static func longForm(version: Int = 2) -> CustomForm {
        var ranges = makeRanges([0, 4, 8])
        ranges[1].name = "Skin asking for hydration"
        ranges[1].note = "Start with a facial hydration at the next visit and check the cheeks again."
        var form = version == 2 ? makeSkinFormV2() : makeSkinForm(version: 1)
        form.indicators = [FormIndicator(id: totalID, name: "Total", ranges: ranges)]
        form.questions[0].text = "How has your skin felt during the day since the last session?"
        return form
    }

    private static var content: FormReviewContent {
        let current = makeAnswer(
            reviewedAnswers + makeAnswers([(40, .text("Started a vitamin C serum every morning")), (60, choices(61))]),
            version: 2
        )
        let older = longForm(version: 1)
        return FormReviewContent.make(
            response: current, form: longForm(), previous: (makeAnswer(earlierAnswers), older), words: reviewWords
        )
    }

    private static var alone: FormReviewContent {
        FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: longForm(version: 1), previous: nil, words: reviewWords
        )
    }

    /// An answer worth zero and questions left empty.
    private static var empty: FormReviewContent {
        FormReviewContent.make(
            response: makeAnswer(makeAnswers([(30, .choices([FormOption.noID]))])), form: longForm(version: 1),
            previous: nil, words: reviewWords
        )
    }

    /// The same form with two scores.
    private static var severalScores: FormReviewContent {
        var form = longForm(version: 1)
        form.indicators.append(FormIndicator(id: makeID(98), name: "Skin barrier", ranges: makeRanges([0, 4])))
        return FormReviewContent.make(
            response: makeAnswer(reviewedAnswers), form: form, previous: (makeAnswer(earlierAnswers), form),
            words: reviewWords
        )
    }

    private static var filter: some View {
        FilterMenu(
            selection: .constant(FormAnswerShows.changed), all: .all, options: [.changed],
            label: { Text($0 == .all ? "formReview.filter.all" : "formReview.filter.changed") },
            identifier: "preview", optionIdentifier: { $0.rawValue },
            shortLabel: { Text($0 == .all ? "formReview.filter.all" : "formReview.filter.changedShort") }
        )
    }

    private static func results(
        _ content: FormReviewContent, gap: FormComparisonGap?, _ context: SnapshotContext
    ) -> some View {
        FormReviewResults(
            content: content, gap: gap, firstName: "Ana", formatters: context.formatters, openPoints: {}
        )
    }

    @Test("The result, the comparison and the answers fit in every language, theme, text size and width")
    func cards() async {
        let content = Self.content
        await ComponentSnapshot("FormReviewCards")
            .state("result with her text") { _ in
                FormResultCard(result: content.results[0], showsName: false)
            }
            .state("result, points and what changed") { context in
                Self.results(content, gap: nil, context)
            }
            .state("first answer, nothing to compare") { context in
                Self.results(Self.alone, gap: .firstAnswer, context)
            }
            .state("other questions, nothing to compare") { context in
                Self.results(Self.alone, gap: .otherQuestions, context)
            }
            .state("the version of the answer before is missing") { context in
                Self.results(Self.alone, gap: .missingVersion, context)
            }
            .sweep()
    }

    @Test("The line of answers, her note and the next answer fit in every language, theme, text size and width")
    func line() async {
        let content = Self.content
        await ComponentSnapshot("FormAnswersLine")
            .state("several scores, the first one big") { context in
                Self.results(Self.severalScores, gap: nil, context)
            }
            .state("questions and answers, with what changed and the points") { _ in
                FormAnswersLine(lines: FormAnswerLine.make(content), rememberTitle: "formRemember.title")
            }
            .state("only what changed, with Filter and what stayed the same") { _ in
                FormAnswersLine(
                    lines: FormAnswerLine.make(content), shows: .changed, filter: AnyView(Self.filter),
                    rememberTitle: "formRemember.another"
                )
            }
            .state("an answer kept in the record") { _ in
                FormAnswersLine(
                    lines: FormAnswerLine.make(content), keptQuestionIDs: [content.answers[0].id],
                    rememberTitle: "formRemember.another"
                )
            }
            .state("a reviewed answer's note") { _ in
                FormReviewNote(
                    note: .constant("Talk about sunscreen on the 10th."), isReviewed: true, hasUnsavedNote: false,
                    isSaved: true
                )
            }
            .state("the next answer") { _ in
                FloatingDock { FormNextAnswerBar(clientID: makeID(1), clientName: "Bia Lima", action: {}) }
            }
            .state("an answer that changed, in Latin letters") { _ in
                FormComparedAnswerRow(row: .init(
                    id: totalID, question: "Where does it feel driest?", earlierQuestion: nil, before: "Cheeks",
                    after: "Forehead, Cheeks", answerReworded: false, isSame: false
                ))
            }
            .state("a question and an answer she reworded") { _ in
                FormComparedAnswerRow(row: .init(
                    id: totalID, question: "Where does it feel driest?", earlierQuestion: "Where is it dry?",
                    before: "On the cheeks", after: "Cheeks", answerReworded: true, isSame: true
                ))
            }
            .state("a form that adds up no points") { _ in
                FormPointsOfferLine(setUp: {})
            }
            .state("what added no points") { _ in
                FormUncountedList(result: Self.empty.results[0])
            }
            .sweep()
    }

    @Test("Her part of the form, empty and filled in, fits in every language, theme, text size and width (D214)")
    func office() async {
        let questions = FormOfficeAnswers.questions(of: makeOfficeForm())
        let filled: [UUID: FormAnswerValue] = [
            makeID(70): .text("Closed comedones on the forehead and cheeks, symmetric; mild inflammation on the chin."),
            makeID(80): .choices([FormOption.yesID]),
            makeID(90): .choices([makeID(92)])
        ]
        await ComponentSnapshot("FormOfficeCard")
            .state("empty") { _ in FormOfficeCard(questions: questions, values: .constant([:])) }
            .state("filled in") { _ in FormOfficeCard(questions: questions, values: .constant(filled)) }
            .sweep()
    }

    @Test("What a field says now and what it will say fit in every language, theme, text size and width")
    func remember() async {
        let words = ClientFieldRows.Row(
            key: "routine", name: "Home routine", setting: nil,
            entry: RecordFieldEntry(key: "routine", name: "Home routine", kind: .text, value: "Gentle cleanser")
        )
        let choice = ClientFieldRows.Row(
            key: "skin", name: "Skin type",
            setting: RecordFieldSetting(
                profession: .esthetician, key: "skin", customName: "Skin type", isOn: true, kind: .choice,
                options: ["Combination", "Dry"], place: .client
            ),
            entry: nil
        )
        await ComponentSnapshot("FormRememberChange")
            .state("words") { context in
                FormRememberChange(
                    row: words, value: .constant("Gentle cleanser; sunscreen almost never"), now: "Gentle cleanser",
                    source: context.string("formRemember.title"), openSource: {}
                )
            }
            .state("a choice, from empty") { context in
                FormRememberChange(
                    row: choice, value: .constant("Dry"), now: context.string("beforeAfter.empty"),
                    source: context.string("formRemember.title"), openSource: {}
                )
            }
            .state("the answer and Change at its end") { _ in
                FormRememberAnswerSection(
                    questionID: .constant(nil), questions: makeSkinForm().questions,
                    answer: "A bit tight after cleansing", question: "1. How has your skin felt during the day?"
                )
            }
            .sweep()
    }
}
