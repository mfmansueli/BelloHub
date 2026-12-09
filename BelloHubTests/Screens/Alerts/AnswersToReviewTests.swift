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

        #expect(answers.items.map(\.id) == [newer.id, older.id])
        #expect(answers.items.last?.clientName == "Ana Costa")
        #expect(answers.items.first?.clientName == nil, "a client no longer in her lists")
        #expect(answers.items.allSatisfy { $0.formTitle == "Skin check" })
        #expect(AnswersToReview.make([seen], clientNames: [:], formTitle: { _ in nil }).isEmpty)
    }
}
