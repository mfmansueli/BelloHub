//
//  ClientDocumentGroupsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientDocumentGroups")
struct ClientDocumentGroupsTests {
    private let link = ClientFormLinkStatus(id: "l1", formTitle: "Skin", isShared: true, at: TestClock.days(-1))

    private func answer(_ daysAgo: Int, reviewed: Bool) -> ClientFormAnswerLine {
        ClientFormAnswerLine(
            id: UUID(), formTitle: "Skin", version: 1, at: TestClock.days(-daysAgo), isReviewed: reviewed
        )
    }

    @Test("Nothing to show is empty")
    func empty() {
        #expect(ClientDocumentGroups(links: [], forms: [], newFormIDs: [], answers: [], papers: []).isEmpty)
    }

    @Test("A link waits, what she has not looked at is to see, the rest is kept, newest first, each once")
    func groups() {
        let new = makeHealthForm(signedAt: TestClock.days(-2))
        let old = makeHealthForm(signedAt: TestClock.days(-90))
        let undated = makeHealthForm(signedAt: nil)
        let toSee = answer(1, reviewed: false)
        let seen = answer(30, reviewed: true)
        let consent = makeConsentRecord(daysAgo: 10)
        let found = ClientDocumentGroups(
            links: [link], forms: [old, undated, new], newFormIDs: [new.id], answers: [seen, toSee],
            papers: [.consent(consent)]
        )
        #expect(found.waiting == [.link(link)])
        #expect(found.toSee == [.answer(toSee), .healthForm(new)])
        #expect(found.kept == [.consent(consent), .answer(seen), .healthForm(old), .healthForm(undated)])
        let all = found.waiting + found.toSee + found.kept
        #expect(Set(all.map(\.id)).count == all.count)
    }
}
