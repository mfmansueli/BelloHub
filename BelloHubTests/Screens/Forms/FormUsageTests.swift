//
//  FormUsageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// F6 and A19-detalhe (D219): answered (signed), waiting and expired, counted from the answers and the links.
@Suite("FormUsage")
struct FormUsageTests {
    private let states: [FormLinkState] = [.created, .shared, .copied, .answered, .expired, .ended, .ending]

    @Test("A form counts its answers; the open links wait; turned-off links count nowhere")
    func form() {
        let usage = FormUsage.make(kind: .questions, answers: 5, linkStates: states)
        #expect(usage == FormUsage(done: 5, waiting: 3, expired: 1))
    }

    @Test("Answers not read yet: the answered links are counted instead, never a zero")
    func answersUnknown() {
        #expect(FormUsage.make(kind: .questions, answers: nil, linkStates: states).done == 1)
    }

    @Test("A consent and the health form count their answered links")
    func consent() {
        #expect(FormUsage.make(kind: .consent, answers: 9, linkStates: states).done == 1)
        #expect(FormUsage.make(kind: nil, answers: nil, linkStates: [.answered, .answered]).done == 2)
    }
}
