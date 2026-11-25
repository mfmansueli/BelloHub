//
//  PushEventTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the app reads from a push payload (API.md section 7): kind, id and, since D67, whether the server showed an
/// alert for a mailbox item.
@Suite("PushEvent")
struct PushEventTests {
    @Test("A mailbox push that showed the server's alert says so; a wake-up only does not")
    func alerted() throws {
        let alerted = try #require(
            PushEvent(userInfo: ["kind": "mailbox", "id": "ck-1", "alerted": "1"], wasOpened: false)
        )
        #expect(alerted.kind == .mailbox)
        #expect(alerted.id == "ck-1")
        #expect(alerted.alerted)

        let silent = try #require(PushEvent(userInfo: ["kind": "mailbox", "id": "ck-1"], wasOpened: false))
        #expect(!silent.alerted)
    }

    @Test("A payload that is not ours is no event")
    func notOurs() {
        #expect(PushEvent(userInfo: ["aps": ["alert": "hi"]], wasOpened: false) == nil)
        #expect(PushEvent(userInfo: ["kind": "unknown"], wasOpened: false) == nil)
    }
}
