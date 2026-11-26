//
//  NotificationOfferTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// ENTRY-02: notifications are offered once their use is clear (a visit coming, or her page online), never before and
/// never after the system asked.
@Suite("NotificationOffer")
struct NotificationOfferTests {
    @Test("Her page online is reason enough, even on a day with no visit")
    func pageOnline() {
        #expect(NotificationOffer.shows(undecided: true, hasUpcomingVisit: false, isPageLive: true))
        #expect(NotificationOffer.shows(undecided: true, hasUpcomingVisit: true, isPageLive: false))
    }

    @Test("Nothing to wait for yet: no offer (never at launch)")
    func noReasonYet() {
        #expect(!NotificationOffer.shows(undecided: true, hasUpcomingVisit: false, isPageLive: false))
    }

    @Test("Once the system asked, the offer never comes back")
    func alreadyAsked() {
        #expect(!NotificationOffer.shows(undecided: false, hasUpcomingVisit: true, isPageLive: true))
    }
}
