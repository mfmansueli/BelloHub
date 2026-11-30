//
//  FormLinkRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormLinkRules")
struct FormLinkRulesTests {
    private let day: TimeInterval = 86_400

    @Test("A link is created, then shared, then answered; past its 30 days without an answer it expired")
    func states() {
        let link = makeFormLink()
        #expect(FormLinkRules.state(of: link, now: formsNow) == .created)
        let shared = FormLinkRules.shared(link, via: .whatsApp, now: formsNow.addingTimeInterval(60))
        #expect(FormLinkRules.state(of: shared, now: formsNow) == .shared)
        #expect(FormLinkRules.state(of: shared, now: formsNow.addingTimeInterval(30 * day)) == .expired)
        let answered = FormLinkRules.answered(shared, answerID: makeID(7), at: formsNow.addingTimeInterval(29 * day))
        #expect(FormLinkRules.state(of: answered, now: formsNow.addingTimeInterval(40 * day)) == .answered)
    }

    @Test("Sharing again keeps the first share time and records the latest channel")
    func shareKeepsFirstTime() {
        let first = FormLinkRules.shared(makeFormLink(), via: .whatsApp, now: formsNow)
        let again = FormLinkRules.shared(first, via: .copy, now: formsNow.addingTimeInterval(3_600))
        #expect(again.sharedAt == formsNow)
        #expect(again.sharedVia == .copy)
    }

    @Test("A second answer never replaces the first")
    func firstAnswerStays() {
        let once = FormLinkRules.answered(makeFormLink(), answerID: makeID(7), at: formsNow)
        let twice = FormLinkRules.answered(once, answerID: makeID(8), at: formsNow.addingTimeInterval(60))
        #expect(twice == once)
    }

    @Test("The waiting link is the newest open one of that client; answered and expired ones never wait")
    func waitingLink() {
        let client = makeID(500)
        let old = makeFormLink(clientID: client, createdAt: formsNow.addingTimeInterval(-2 * day))
        let new = makeFormLink(clientID: client, createdAt: formsNow.addingTimeInterval(-day))
        let answered = makeFormLink(clientID: client, createdAt: formsNow, answeredAt: formsNow)
        let expired = makeFormLink(clientID: client, createdAt: formsNow.addingTimeInterval(-31 * day))
        let other = makeFormLink(clientID: makeID(501), createdAt: formsNow)
        let links = [old, new, answered, expired, other]
        #expect(FormLinkRules.waitingLink(for: client, among: links, now: formsNow)?.id == new.id)
        #expect(FormLinkRules.waitingLink(for: makeID(502), among: links, now: formsNow) == nil)
    }

    @Test("Asking again for the same client and version finds the open link instead of making another")
    func openLinkPerTarget() {
        let link = makeFormLink()
        let target = FormLinkTarget.custom(formID: makeID(1), version: 1)
        #expect(FormLinkRules.openLink(for: makeID(500), target: target, among: [link], now: formsNow) == link)
        let next = FormLinkTarget.custom(formID: makeID(1), version: 2)
        #expect(FormLinkRules.openLink(for: makeID(500), target: next, among: [link], now: formsNow) == nil)
    }

    @Test("Her own forms need Pro to send; the health form never does (D121)")
    func pro() {
        let free = FormsAccess(hasPro: false)
        #expect(FormLinkRules.needsPro(.custom(formID: makeID(1), version: 1), access: free))
        #expect(!FormLinkRules.needsPro(.health(version: 3), access: free))
        #expect(!FormLinkRules.needsPro(.custom(formID: makeID(1), version: 1), access: FormsAccess(hasPro: true)))
    }
}
