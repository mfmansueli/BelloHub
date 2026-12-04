//
//  FormPageItemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormPageItem")
struct FormPageItemTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func answer(_ id: Int, daysAgo: Double, isNew: Bool = false) -> FormAnswerRow {
        FormAnswerRow.make(
            makeAnswer(
                reviewedAnswers, submittedAt: formsNow.addingTimeInterval(-daysAgo * 86_400),
                reviewedAt: isNew ? nil : formsNow, id: makeID(id)
            ),
            clientName: "Ana", form: makeSkinForm()
        )
    }

    private func ids(
        answers: [FormAnswerRow], links: [FormLinkEntry] = [], filter: FormPageFilter
    ) -> [UUID] {
        FormPageItem.months(answers: answers, links: links, filter: filter, calendar: calendar)
            .flatMap(\.items).map(\.id)
    }

    @Test("Answers and waiting links are one line, the newest first, under their months")
    func oneLine() {
        let months = FormPageItem.months(
            answers: [answer(1, daysAgo: 40), answer(2, daysAgo: 0)], links: [], filter: .all, calendar: calendar
        )
        #expect(months.count == 2 && months.flatMap(\.items).map(\.id) == [makeID(2), makeID(1)])
    }

    @Test("To see has only the answers she has not seen")
    func toSee() {
        let answers = [answer(1, daysAgo: 1), answer(2, daysAgo: 2, isNew: true)]
        #expect(ids(answers: answers, filter: .toSee) == [makeID(2)])
    }

    @Test("An answered link is not shown beside its answer, only under Links")
    func answeredLink() {
        let link = makeFormLink(answeredAt: formsNow, id: makeID(30))
        let links = [FormLinkEntry(link: link, state: .answered, clientName: "Ana")]
        #expect(ids(answers: [answer(1, daysAgo: 1)], links: links, filter: .all) == [makeID(1)])
        #expect(ids(answers: [answer(1, daysAgo: 1)], links: links, filter: .links) == [makeID(30)])
    }

    @Test("A link stands on the day of what its row says")
    func linkDate() {
        let link = makeFormLink(answeredAt: formsNow, id: makeID(30))
        #expect(FormPageItem.date(of: link, state: .answered) == formsNow)
        #expect(FormPageItem.date(of: link, state: .shared) == link.createdAt)
        #expect(FormPageItem.date(of: link, state: .expired) == link.expiresAt)
    }
}
