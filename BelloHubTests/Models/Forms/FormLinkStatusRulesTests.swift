//
//  FormLinkStatusRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormLinkStatusRules")
struct FormLinkStatusRulesTests {
    private let day: TimeInterval = 86_400

    @Test("Made, copied or shared waits; answered is to review until she opens it; expired; turned off has none")
    func mapping() {
        let made = makeFormLink()
        let shared = makeFormLink(sharedAt: formsNow)
        var answered = makeFormLink(sharedAt: formsNow, answeredAt: formsNow)
        answered.answerID = makeID(9)
        var ended = makeFormLink(sharedAt: formsNow)
        ended.cancelledAt = formsNow
        var ending = makeFormLink(sharedAt: formsNow)
        ending.cancelRequestedAt = formsNow
        let later = formsNow.addingTimeInterval(day)

        #expect(FormLinkStatusRules.status(of: made, answerIsNew: nil, now: later) == .waiting)
        #expect(FormLinkStatusRules.status(of: shared, answerIsNew: nil, now: later) == .waiting)
        #expect(FormLinkStatusRules.status(of: answered, answerIsNew: true, now: later) == .toReview)
        #expect(FormLinkStatusRules.status(of: answered, answerIsNew: nil, now: later) == .toReview)
        #expect(FormLinkStatusRules.status(of: answered, answerIsNew: false, now: later) == .kept)
        #expect(FormLinkStatusRules.status(of: shared, answerIsNew: nil, now: shared.expiresAt) == .expired)
        #expect(FormLinkStatusRules.status(of: ended, answerIsNew: nil, now: later) == nil)
        #expect(FormLinkStatusRules.status(of: ending, answerIsNew: nil, now: later) == nil)
    }

    @Test("A chip only when it says something new: Expired in Waiting, nothing in Kept, all elsewhere")
    func chips() {
        #expect(FormLinkStatusRules.showsChip(.expired, in: .waiting))
        #expect(!FormLinkStatusRules.showsChip(.waiting, in: .waiting))
        #expect(FormLinkStatus.allCases.allSatisfy { !FormLinkStatusRules.showsChip($0, in: .kept) })
        #expect(FormLinkStatus.allCases.allSatisfy { FormLinkStatusRules.showsChip($0, in: .other) })
    }

    @Test("Her form's answer, a health form and a signed consent (D231) wait while they are new")
    func answerIsNew() {
        var form = makeFormLink(sharedAt: formsNow, answeredAt: formsNow)
        form.answerID = makeID(9)
        var health = makeFormLink(target: .health(version: 2), sharedAt: formsNow, answeredAt: formsNow)
        health.answerID = makeID(8)
        var consent = form
        consent.formKind = .consent

        #expect(FormLinkStatusRules.answerIsNew(makeFormLink(), newResponseIDs: [], newHealthFormIDs: []) == nil)
        #expect(FormLinkStatusRules.answerIsNew(form, newResponseIDs: [makeID(9)], newHealthFormIDs: []) == true)
        #expect(FormLinkStatusRules.answerIsNew(form, newResponseIDs: [], newHealthFormIDs: [makeID(9)]) == false)
        #expect(FormLinkStatusRules.answerIsNew(health, newResponseIDs: [], newHealthFormIDs: [makeID(8)]) == true)
        #expect(FormLinkStatusRules.answerIsNew(consent, newResponseIDs: [makeID(9)], newHealthFormIDs: []) == false)
        #expect(FormLinkStatusRules.answerIsNew(
            consent, newResponseIDs: [], newHealthFormIDs: [], newConsentIDs: [makeID(9)]
        ) == true, "signed by link and not opened yet")
        #expect(FormLinkStatusRules.answerIsNew(
            form, newResponseIDs: [], newHealthFormIDs: [], newConsentIDs: [makeID(9)]
        ) == false, "only a consent's link reads the consents")
    }

    @Test("An expired link stays 7 days with Send again, unless a newer link of the same form went to her")
    func recentlyExpired() {
        let old = makeFormLink(createdAt: formsNow.addingTimeInterval(-32 * day), sharedAt: formsNow, id: makeID(1))
        let other = makeFormLink(
            clientID: makeID(501), createdAt: formsNow.addingTimeInterval(-32 * day), sharedAt: formsNow, id: makeID(2)
        )
        let stale = makeFormLink(
            target: .health(version: 2), createdAt: formsNow.addingTimeInterval(-40 * day), sharedAt: formsNow,
            id: makeID(3)
        )

        #expect(FormLinkStatusRules.recentlyExpired([old, other, stale], clientID: makeID(500), now: formsNow) == [old])

        let again = makeFormLink(createdAt: formsNow.addingTimeInterval(-day), sharedAt: formsNow, id: makeID(4))
        #expect(FormLinkStatusRules.recentlyExpired([old, again], clientID: makeID(500), now: formsNow).isEmpty)
    }
}
