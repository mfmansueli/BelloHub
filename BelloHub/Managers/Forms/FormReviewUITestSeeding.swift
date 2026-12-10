//
//  FormReviewUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiFormAnswers` adds to the vault for the answer review's UI tests (FORMS-C, D133): one of her forms that
/// scores points ("Skin follow-up", versions 1 and 2, the second with one more question) and two answers from the
/// seeded client Ana Costa: one to version 1 a month ago, already reviewed, and one to version 2 today, new ("Para
/// ver"). Run it with `-uiSeed clientWithHealth`. `-uiFormAnswersUnscored` seeds the same form without points or
/// ranges, so the review opens the plain answer page (the capture pass's F16). DEBUG only.
enum FormReviewUITestSeeding {
    static let argument = "-uiFormAnswers"
    static let unscoredArgument = "-uiFormAnswersUnscored"
    static let formID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000F001") ?? UUID()
    static let newAnswerID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000F101") ?? UUID()
    static let oldAnswerID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000F102") ?? UUID()

    private static let totalID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000F002") ?? UUID()
    private static func id(_ last: Int) -> UUID {
        UUID(uuidString: String(format: "C0FFEE00-0000-4000-8000-%012d", last)) ?? UUID()
    }

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        await FormBoardsUITestSeeding.seedIfRequested(dependencies, arguments: arguments)
        let unscored = arguments.contains(unscoredArgument)
        guard arguments.contains(argument) || unscored, let repository = dependencies.vault.repository else { return }
        let now = Date()
        let monthAgo = now.addingTimeInterval(-30 * 86_400)
        let first = form(version: 1, createdAt: monthAgo, scores: !unscored)
        var second = form(version: 2, createdAt: now.addingTimeInterval(-86_400), scores: !unscored)
        second.questions.append(CustomFormQuestion(
            id: id(60), text: "How does your skin feel right after washing?", kind: .singleChoice, options: [
                option(61, "Tight", points: 2), option(62, "Comfortable", points: 0)
            ]
        ))
        try? await repository.save(first)
        try? await repository.save(second)
        let old = FormResponse(
            id: oldAnswerID, clientID: UITestSeeding.healthClientID, formID: formID, version: 1,
            answers: [answer(10, 12), answer(20, 22), answer(30, FormOption.noID)], linkID: nil,
            sourceItemID: "ui-form-answer-old", submittedAt: monthAgo, receivedAt: monthAgo, reviewedAt: monthAgo
        )
        let new = FormResponse(
            id: newAnswerID, clientID: UITestSeeding.healthClientID, formID: formID, version: 2,
            answers: [answer(10, 13), answer(20, 21, 22), answer(30, FormOption.yesID), answer(60, 61)], linkID: nil,
            sourceItemID: "ui-form-answer-new", submittedAt: now.addingTimeInterval(-600),
            receivedAt: now.addingTimeInterval(-600)
        )
        _ = try? await repository.importFormResponse(old)
        _ = try? await repository.importFormResponse(new)
        await dependencies.inbox.loadForms()
    }

    private static func form(version: Int, createdAt: Date, scores: Bool) -> CustomForm {
        CustomForm(
            formID: formID, version: version, title: "Skin follow-up", questions: [
                CustomFormQuestion(id: id(10), text: "How has your skin felt during the day?", kind: .singleChoice,
                                   options: [option(11, "Comfortable", points: 0), option(12, "A bit tight", points: 1),
                                             option(13, "Tight and flaky", points: 2)]),
                CustomFormQuestion(id: id(20), text: "Where does it feel driest?", kind: .multipleChoice,
                                   isRequired: false,
                                   options: [option(21, "Forehead", points: 1), option(22, "Cheeks", points: 1)]),
                CustomFormQuestion(id: id(30), text: "Did a product sting lately?", kind: .yesNo, options: [
                    FormOption(
                        id: FormOption.yesID, text: "", values: [FormOptionValue(indicatorID: totalID, points: 3)]
                    ),
                    FormOption.no
                ])
            ],
            scoresPoints: scores,
            indicators: !scores ? [] : [FormIndicator(id: totalID, name: "Total", ranges: [
                FormRange(id: id(801), start: 0, name: "Calm skin"),
                FormRange(id: id(802), start: 4, name: "Asking for hydration", note: "Start with a hydrating facial."),
                FormRange(id: id(803), start: 8, name: "Sensitised")
            ])],
            createdAt: createdAt, usedAt: createdAt
        )
    }

    private static func option(_ last: Int, _ text: String, points: Int) -> FormOption {
        FormOption(id: id(last), text: text, values: [FormOptionValue(indicatorID: totalID, points: points)])
    }

    private static func answer(_ question: Int, _ options: Int...) -> FormAnswer {
        FormAnswer(questionID: id(question), value: .choices(options.map(id)))
    }

    private static func answer(_ question: Int, _ option: UUID) -> FormAnswer {
        FormAnswer(questionID: id(question), value: .choices([option]))
    }
}
#endif
