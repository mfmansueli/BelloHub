//
//  ClientFormAnswersTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientFormAnswers")
struct ClientFormAnswersTests {
    private let form = makeSkinForm()

    private func version(_ formID: UUID, _ version: Int) -> CustomForm? {
        formID == form.formID && version == 1 ? form : nil
    }

    private func rangeName(_ range: FormRange, _ index: Int) -> String {
        reviewWords.rangeName(range, index)
    }

    // MARK: - Lines

    @Test func linesAreNewestFirstAndShowHerResultOnlyOnceReviewed() {
        let new = makeAnswer(reviewedAnswers, submittedAt: formsNow)
        let reviewed = makeAnswer(
            earlierAnswers, submittedAt: formsNow.addingTimeInterval(-3_600), reviewedAt: formsNow
        )
        let lines = ClientFormAnswers.lines([reviewed, new], version: version, rangeName: rangeName)
        #expect(lines.map(\.id) == [new.id, reviewed.id])
        #expect(lines.map(\.result) == [nil, "R1"])
        #expect(lines.map(\.isReviewed) == [false, true])
        #expect(lines.first?.formTitle == "Skin follow-up")
    }

    @Test func anAnswerWhoseVersionIsMissingIsLeftOut() {
        let lines = ClientFormAnswers.lines(
            [makeAnswer(reviewedAnswers, version: 7)], version: version, rangeName: rangeName
        )
        #expect(lines.isEmpty)
    }

    @Test func severalIndicatorsNameEachRange() {
        let two = makeSkinForm(indicators: [
            FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 8])),
            FormIndicator(id: hydrationID, name: "Hydration", ranges: makeRanges([0, 2]))
        ])
        let result = ClientFormAnswers.result(makeAnswer(reviewedAnswers), form: two, rangeName: rangeName)
        #expect(result == "Total: R2 · Hydration: R2")
    }

    // MARK: - Para ver and links

    @Test func onlyAnswersNotReviewedAreNews() {
        let new = makeAnswer(reviewedAnswers)
        let news = ClientFormAnswers.news([new, makeAnswer(earlierAnswers, reviewedAt: formsNow)])
        #expect(news.map(\.id) == [new.id.uuidString])
        #expect(news.first?.kind == .formAnswer)
        #expect(news.first?.target == .formAnswer(id: new.id))
    }

    @Test func onlyThisClientsOpenLinksWait() {
        let shared = makeFormLink(createdAt: formsNow, sharedAt: formsNow.addingTimeInterval(60))
        let made = makeFormLink(createdAt: formsNow.addingTimeInterval(-60))
        let answered = makeFormLink(createdAt: formsNow, answeredAt: formsNow)
        let other = makeFormLink(clientID: makeID(501))
        let expired = makeFormLink(createdAt: formsNow.addingTimeInterval(-86_400 * 40))
        let waiting = ClientFormAnswers.waitingLinks(
            [made, answered, other, expired, shared], clientID: makeID(500), now: formsNow.addingTimeInterval(120),
            title: \.title
        )
        #expect(waiting.map(\.id) == [shared.id.uuidString, made.id.uuidString])
        #expect(waiting.map(\.isShared) == [true, false])
        #expect(waiting.first?.at == formsNow.addingTimeInterval(60))
    }

    // MARK: - What changed

    @Test func theFieldsSheUpdatedFromAnAnswerShowTheirLatestChange() throws {
        let first = try #require(
            FormReviewRules.update(before: nil, after: makeFieldEntry(value: "SPF"), now: formsNow)
        )
        let second = try #require(FormReviewRules.update(
            before: first.after, after: makeFieldEntry(value: "SPF and serum"), now: formsNow.addingTimeInterval(60)
        ))
        let skin = try #require(FormReviewRules.update(
            before: makeFieldEntry("skin", name: "Skin type", value: "Oily"),
            after: makeFieldEntry("skin", name: "Skin type", value: "Mixed"), now: formsNow.addingTimeInterval(30)
        ))
        let answers = [
            FormReviewRules.recording(first, on: makeAnswer(reviewedAnswers)),
            FormReviewRules.recording(skin, on: FormReviewRules.recording(second, on: makeAnswer(earlierAnswers)))
        ]
        let changes = ClientFormAnswers.changes(answers)
        #expect(changes.map(\.key) == ["routine", "skin"])
        #expect(changes.first?.from.entry.value == "SPF")
        #expect(changes.first?.to.entry.value == "SPF and serum")
        #expect(changes.last?.from.entry.value == "Oily")
        #expect(changes.map(\.isFromAnswer) == [true, true], "History says where the change came from")
    }

    @Test func anUpdateFromAnEmptyFieldStartsFromEmpty() throws {
        let update = try #require(
            FormReviewRules.update(before: nil, after: makeFieldEntry(value: "SPF"), now: formsNow)
        )
        let changes = ClientFormAnswers.changes([FormReviewRules.recording(update, on: makeAnswer([]))])
        #expect(changes.first?.from.entry.value == "")
        #expect(changes.first?.name == "Home routine")
    }
}
