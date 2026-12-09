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
        let again = FormLinkRules.shared(first, via: .shareSheet, now: formsNow.addingTimeInterval(3_600))
        #expect(again.sharedAt == formsNow)
        #expect(again.sharedVia == .shareSheet)
    }

    @Test("Only copied says copied; a copy after a share stays shared, a share after a copy says shared")
    func copied() {
        let later = formsNow.addingTimeInterval(3_600)
        let copied = FormLinkRules.shared(makeFormLink(), via: .copy, now: formsNow)
        #expect(FormLinkRules.state(of: copied, now: formsNow) == .copied)
        let shared = FormLinkRules.shared(copied, via: .shareSheet, now: later)
        #expect(FormLinkRules.state(of: shared, now: later) == .shared)
        #expect(FormLinkRules.shared(shared, via: .copy, now: later) == shared)
    }

    @Test("Turned off: ending until the server confirms, then ended; an answer that came first wins")
    func turnedOff() {
        let ending = FormLinkRules.cancelRequested(makeFormLink(), now: formsNow)
        #expect(FormLinkRules.state(of: ending, now: formsNow) == .ending)
        #expect(FormLinkRules.awaitsCancellation(ending, now: formsNow))
        #expect(!FormLinkState.ending.isOpen && !FormLinkState.ending.isClosed)
        let ended = FormLinkRules.cancelled(ending, at: formsNow.addingTimeInterval(60))
        #expect(FormLinkRules.state(of: ended, now: formsNow.addingTimeInterval(40 * day)) == .ended)
        #expect(!FormLinkRules.awaitsCancellation(ended, now: formsNow))
        let raced = FormLinkRules.answered(ending, answerID: makeID(7), at: formsNow.addingTimeInterval(30))
        #expect(FormLinkRules.state(of: raced, now: formsNow.addingTimeInterval(60)) == .answered)
        #expect(raced.cancelRequestedAt == formsNow, "the steps still say she asked to turn it off")
    }

    @Test("Only an open link can be turned off; an ending one past its 30 days is simply expired")
    func turnOffOnlyOpen() {
        let answered = FormLinkRules.answered(makeFormLink(), answerID: makeID(7), at: formsNow)
        #expect(FormLinkRules.cancelRequested(answered, now: formsNow) == answered)
        let ending = FormLinkRules.cancelRequested(makeFormLink(), now: formsNow)
        let later = formsNow.addingTimeInterval(31 * day)
        #expect(FormLinkRules.state(of: ending, now: later) == .expired)
        #expect(!FormLinkRules.awaitsCancellation(ending, now: later))
        let link = makeFormLink()
        #expect(FormLinkRules.cancelled(link, at: formsNow) == link, "never asked, never ended")
    }

    @Test("A creation never confirmed is retried with the same link for a day, for the same client and version only")
    func pending() {
        var attempt = makeFormLink()
        attempt.pendingSince = formsNow
        let target = FormLinkTarget.custom(formID: makeID(1), version: 1)
        func found(_ client: UUID, _ target: FormLinkTarget, after seconds: TimeInterval) -> FormLink? {
            FormLinkRules.pendingLink(
                for: client, target: target, among: [attempt, makeFormLink()], now: formsNow.addingTimeInterval(seconds)
            )
        }
        #expect(found(makeID(500), target, after: 3_600)?.id == attempt.id)
        #expect(found(makeID(501), target, after: 3_600) == nil)
        #expect(found(makeID(500), .custom(formID: makeID(1), version: 2), after: 3_600) == nil)
        #expect(found(makeID(500), target, after: day) == nil)
    }

    @Test("Once confirmed, an older copy never makes it unconfirmed again")
    func mergeKeepsConfirmation() {
        var attempt = makeFormLink(id: makeID(9))
        attempt.pendingSince = formsNow
        let confirmed = makeFormLink(id: makeID(9))
        #expect(FormLinkRules.merged(attempt, over: confirmed).pendingSince == nil)
        #expect(FormLinkRules.merged(confirmed, over: attempt).pendingSince == nil)
        #expect(FormLinkRules.merged(attempt, over: attempt).pendingSince == formsNow)
    }

    @Test("A second answer never replaces the first")
    func firstAnswerStays() {
        let once = FormLinkRules.answered(makeFormLink(), answerID: makeID(7), at: formsNow)
        let twice = FormLinkRules.answered(once, answerID: makeID(8), at: formsNow.addingTimeInterval(60))
        #expect(twice == once)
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

    // MARK: - Opened (P6, D230)

    @Test("Opened keeps the earliest time; merging two copies keeps it too")
    func opened() {
        let link = makeFormLink(sharedAt: formsNow)
        let first = FormLinkRules.opened(link, at: formsNow.addingTimeInterval(60))
        let later = FormLinkRules.opened(first, at: formsNow.addingTimeInterval(600))
        let earlier = FormLinkRules.opened(first, at: formsNow.addingTimeInterval(30))

        #expect(first.openedAt == formsNow.addingTimeInterval(60))
        #expect(later == first, "a later reading never moves it")
        #expect(earlier.openedAt == formsNow.addingTimeInterval(30))
        #expect(FormLinkRules.merged(first, over: link).openedAt == first.openedAt)
        #expect(FormLinkRules.merged(link, over: first).openedAt == first.openedAt)
    }

    @Test("Only sent, open links not known to be opened are asked about")
    func awaitingOpening() {
        let sent = makeFormLink(sharedAt: formsNow, id: makeID(1))
        let notSent = makeFormLink(id: makeID(2))
        let opened = FormLinkRules.opened(makeFormLink(sharedAt: formsNow, id: makeID(3)), at: formsNow)
        var answered = makeFormLink(sharedAt: formsNow, answeredAt: formsNow, id: makeID(4))
        answered.answerID = makeID(9)
        var pending = makeFormLink(sharedAt: formsNow, id: makeID(5))
        pending.pendingSince = formsNow

        #expect(FormLinkRules.awaitingOpening([sent, notSent, opened, answered, pending], now: formsNow) == [sent])
        #expect(FormLinkRules.awaitingOpening([sent], now: sent.expiresAt).isEmpty, "an expired link is not asked")
    }
}
