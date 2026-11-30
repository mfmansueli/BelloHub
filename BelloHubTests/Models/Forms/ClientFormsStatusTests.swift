//
//  ClientFormsStatusTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientFormsStatus")
struct ClientFormsStatusTests {
    @Test("A record shows its client's waiting link with its state and only its new answers, newest first")
    func status() {
        let client = makeID(500)
        let shared = makeFormLink(clientID: client, sharedAt: formsNow)
        let older = makeFormResponse(clientID: client, source: "a", receivedAt: formsNow.addingTimeInterval(-60))
        let newer = makeFormResponse(clientID: client, source: "b", receivedAt: formsNow)
        let someoneElse = makeFormResponse(clientID: makeID(501), source: "c")
        let status = ClientFormsStatus.make(
            clientID: client, links: [shared], newResponses: [older, someoneElse, newer], now: formsNow
        )
        #expect(status.waitingLink?.id == shared.id)
        #expect(status.waitingState == .shared)
        #expect(status.newResponses.map(\.sourceItemID) == ["b", "a"])
        #expect(status.hasNews)
    }

    @Test("Nothing waiting and nothing new is the empty status")
    func empty() {
        let status = ClientFormsStatus.make(clientID: makeID(500), links: [], newResponses: [], now: formsNow)
        #expect(status == .empty)
    }
}
