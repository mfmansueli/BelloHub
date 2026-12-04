//
//  HomeOfferTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// One offer at a time on Home (D162).
@Suite("HomeOffer")
struct HomeOfferTests {
    @Test("What she can put away goes first, then the page, then notifications")
    func order() {
        let few = RegistrationNudge.Card.fewLeft(remaining: 2)

        #expect(HomeOffer.current(registration: few, page: .goOnline, notifications: true) == .registration(few))
        #expect(HomeOffer.current(registration: nil, page: .failed, notifications: true) == .page(.failed))
        #expect(HomeOffer.current(registration: nil, page: nil, notifications: true) == .notifications)
        #expect(HomeOffer.current(registration: nil, page: nil, notifications: false) == nil)
    }

    @Test("Only the page offer moves to the notice slot, with its step")
    func place() {
        #expect(HomeOffer.page(.goOnline).pageStep == .goOnline)
        #expect(HomeOffer.notifications.pageStep == nil)
        #expect(HomeOffer.registration(.usedUp).pageStep == nil)
    }
}
