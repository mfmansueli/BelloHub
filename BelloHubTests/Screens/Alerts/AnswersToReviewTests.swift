//
//  AnswersToReviewTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AnswersToReview")
struct AnswersToReviewTests {
    @Test("Only the answers she has not opened, newest first, with the client and the form")
    func make() {
        let older = makeFormResponse(source: "a", receivedAt: formsNow.addingTimeInterval(-3_600))
        let newer = makeFormResponse(clientID: makeID(501), source: "b", receivedAt: formsNow)
        let seen = makeFormResponse(source: "c", receivedAt: formsNow, reviewedAt: formsNow)

        let answers = AnswersToReview.make(
            [older, newer, seen], clientNames: [makeID(500): "Ana Costa"],
            formTitle: { $0 == makeID(1) ? "Skin check" : nil }
        )

        #expect(answers.items.map(\.id) == [newer.id.uuidString, older.id.uuidString])
        #expect(answers.items.last?.clientName == "Ana Costa")
        #expect(answers.items.first?.clientName == nil, "a client no longer in her lists")
        #expect(answers.items.allSatisfy { $0.formTitle == "Skin check" })
        #expect(AnswersToReview.make([seen], clientNames: [:], formTitle: { _ in nil }).isEmpty)
    }

    @Test("A health form filed by link waits there too, opening its answers, among the answers by time")
    func healthForms() {
        let answer = makeFormResponse(source: "a", receivedAt: formsNow.addingTimeInterval(-3_600))
        let health = HealthFormImport(id: "item-9", clientID: makeID(500), formID: makeID(9), at: formsNow)

        let answers = AnswersToReview.make(
            [answer], healthForms: [health], clientNames: [makeID(500): "Ana Costa"], formTitle: { _ in "Skin" }
        )

        #expect(answers.items.map(\.id) == ["health.item-9", answer.id.uuidString])
        #expect(answers.items.first?.opens == .healthForm(itemID: "item-9", formID: makeID(9)))
        #expect(answers.items.first?.formTitle == nil, "the row says Health form")
    }
}
