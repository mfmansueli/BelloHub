//
//  CustomFormFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

// Factories for her forms' tests. The skin form follows the approved prototype ("Skin follow-up"): one indicator,
// three ranges from 0, 4 and 8 points.

let formsNow = Date(timeIntervalSince1970: 1_800_000_000)

func makeID(_ last: Int) -> UUID {
    UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", last)) ?? UUID()
}

let totalID = makeID(900)
let hydrationID = makeID(901)

func makeOption(_ id: Int, _ text: String, total: Int = 0, hydration: Int = 0) -> FormOption {
    FormOption(id: makeID(id), text: text, values: [
        FormOptionValue(indicatorID: totalID, points: total),
        FormOptionValue(indicatorID: hydrationID, points: hydration),
    ])
}

func makeQuestion(
    _ id: Int, _ kind: FormQuestionKind = .singleChoice, text: String = "Question", required: Bool = true,
    options: [FormOption] = []
) -> CustomFormQuestion {
    CustomFormQuestion(id: makeID(id), text: text, kind: kind, isRequired: required, options: options)
}

func makeRanges(_ starts: [Int]) -> [FormRange] {
    starts.enumerated().map { FormRange(id: makeID(800 + $0.offset), start: $0.element, name: "R\($0.offset + 1)") }
}

func makeSkinForm(version: Int = 1, usedAt: Date? = nil, indicators: [FormIndicator]? = nil) -> CustomForm {
    CustomForm(
        formID: makeID(1), version: version, title: "Skin follow-up", details: "About two minutes.",
        questions: [
            makeQuestion(10, options: [
                makeOption(11, "Comfortable"), makeOption(12, "A bit tight", total: 1),
                makeOption(13, "Tight and flaky", total: 2, hydration: 2),
            ]),
            makeQuestion(20, .multipleChoice, required: false, options: [
                makeOption(21, "Forehead", total: 1), makeOption(22, "Cheeks", total: 1, hydration: 1),
                makeOption(23, "Around the mouth", total: 1), makeOption(24, "Nowhere"),
            ]),
            makeQuestion(30, .yesNo, options: [
                FormOption(id: FormOption.yesID, text: "", values: [FormOptionValue(indicatorID: totalID, points: 3)]),
                FormOption.no,
            ]),
            makeQuestion(40, .text, required: false),
            makeQuestion(50, .number, required: false),
        ],
        scoresPoints: true,
        indicators: indicators ?? [FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 8]))],
        createdAt: formsNow, usedAt: usedAt
    )
}

func makeAnswers(_ pairs: [(Int, FormAnswerValue)]) -> [FormAnswer] {
    pairs.map { FormAnswer(questionID: makeID($0.0), value: $0.1) }
}

func choices(_ ids: Int...) -> FormAnswerValue {
    .choices(ids.map(makeID))
}
