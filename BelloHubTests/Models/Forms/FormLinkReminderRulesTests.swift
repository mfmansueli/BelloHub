//
//  FormLinkReminderRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormLinkReminderRules")
struct FormLinkReminderRulesTests {
    @Test("A sent link calls for a reminder 2 days after it was sent")
    func twoDays() {
        let link = makeFormLink(sharedAt: formsNow)

        #expect(FormLinkReminderRules.remindFrom(link, now: formsNow) == formsNow.addingTimeInterval(2 * 86_400))
    }

    @Test("No reminder for a link not sent, answered, turned off, still being made, or with no time left")
    func none() {
        var answered = makeFormLink(sharedAt: formsNow, answeredAt: formsNow)
        answered.answerID = makeID(9)
        var ended = makeFormLink(sharedAt: formsNow)
        ended.cancelledAt = formsNow
        var pending = makeFormLink(sharedAt: formsNow)
        pending.pendingSince = formsNow
        let late = makeFormLink(createdAt: formsNow.addingTimeInterval(-29 * 86_400), sharedAt: formsNow)

        for link in [makeFormLink(), answered, ended, pending, late] {
            #expect(FormLinkReminderRules.remindFrom(link, now: formsNow) == nil)
        }
    }
}
