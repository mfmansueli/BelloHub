//
//  ConsentReviewRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ConsentReviewRules")
struct ConsentReviewRulesTests {
    @Test("Only a consent signed by link and not opened yet waits for her look")
    func needsReview() {
        #expect(ConsentReviewRules.needsReview(makeConsentRecord(source: .link)))
        #expect(!ConsentReviewRules.needsReview(makeConsentRecord(source: .link, seenAt: TestClock.now)))
        #expect(!ConsentReviewRules.needsReview(makeConsentRecord(isSigned: false, source: .link)), "not signed")
        #expect(!ConsentReviewRules.needsReview(makeConsentRecord()), "a paper she noted herself is kept at once")
        #expect(!ConsentReviewRules.needsReview(makeConsentRecord(isSigned: false)))
        #expect(!ConsentReviewRules.needsReview(makeConsentRecord(source: .inPerson)), "signed in front of her (P4)")
    }

    @Test("Opening it marks it seen once; a second opening keeps the first date")
    func opened() {
        let signed = makeConsentRecord(source: .link)
        let first = ConsentReviewRules.opened(signed, now: TestClock.now)
        let again = ConsentReviewRules.opened(first, now: TestClock.days(2))

        #expect(first.seenAt == TestClock.now)
        #expect(!ConsentReviewRules.needsReview(first))
        #expect(again == first)
    }

    @Test("Seen wins over a copy read before she opened it, in either order, with the first date")
    func mergedSeenWins() {
        let unseen = makeConsentRecord(label: "Peel", source: .link)
        var seen = unseen
        seen.seenAt = TestClock.days(-1)
        var seenLater = unseen
        seenLater.seenAt = TestClock.now

        #expect(ConsentReviewRules.merged(unseen, over: seen).seenAt == TestClock.days(-1), "a refiled copy")
        #expect(ConsentReviewRules.merged(seen, over: unseen).seenAt == TestClock.days(-1))
        #expect(ConsentReviewRules.merged(seenLater, over: seen).seenAt == TestClock.days(-1), "two iPhones")
        #expect(ConsentReviewRules.merged(unseen, over: unseen).seenAt == nil)
    }

    @Test("The rest of the incoming record is what is stored")
    func mergedKeepsIncoming() {
        var stored = makeConsentRecord(label: "Peel", source: .link, seenAt: TestClock.now)
        stored.note = "old"
        var incoming = stored
        incoming.seenAt = nil
        incoming.note = "new"

        let merged = ConsentReviewRules.merged(incoming, over: stored)

        #expect(merged.note == "new")
        #expect(merged.seenAt == TestClock.now)
    }
}
