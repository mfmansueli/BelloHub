//
//  HomePageOfferTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// HOME-01: Home shows the card that puts her page online until a page exists for clients, and never after she took
/// it offline herself.
@Suite("HomePageOffer")
struct HomePageOfferTests {
    @Test("A page never published, or whose first publish is running or failed, shows the card")
    func notOnlineYet() {
        #expect(HomePageOffer.shows(.notOnline, confirming: false))
        #expect(HomePageOffer.shows(.publishing(wasOnline: false), confirming: false))
        #expect(HomePageOffer.shows(.error(.needsService, wasOnline: false), confirming: false))
        #expect(HomePageOffer.shows(.error(.offline, wasOnline: false), confirming: false))
    }

    @Test("Once the link works for clients the card goes away, even while a later publish runs or fails")
    func live() {
        #expect(!HomePageOffer.shows(.online, confirming: false))
        #expect(!HomePageOffer.shows(.paused(until: nil), confirming: false))
        #expect(!HomePageOffer.shows(.blocked(.needsService), confirming: false))
        #expect(!HomePageOffer.shows(.publishing(wasOnline: true), confirming: false))
        #expect(!HomePageOffer.shows(.error(.offline, wasOnline: true), confirming: false))
    }

    @Test("With her link saved the card goes online in one tap; without one it says the link is missing (D115)")
    func step() {
        #expect(HomePageOffer.step(.notOnline, slug: "maria") == .goOnline)
        #expect(HomePageOffer.step(.notOnline, slug: nil) == .needsLink)
        #expect(HomePageOffer.step(.notOnline, slug: "") == .needsLink)
        #expect(HomePageOffer.step(.publishing(wasOnline: false), slug: "maria") == .working)
        #expect(HomePageOffer.step(.error(.needsService, wasOnline: false), slug: "maria") == .failed)
    }

    @Test("Only values missing: the card offers Set prices; anything else missing: it names what (H2, D261)")
    func missing() {
        let prices = HomePageOffer.step(.notOnline, slug: "maria", missing: [.services], servicesGap: .noValue)
        #expect(prices == .setPrices)
        let noService = HomePageOffer.step(.notOnline, slug: "maria", missing: [.services], servicesGap: .allOff)
        #expect(noService == .incomplete(HomePageOffer.Missing(items: [.services], mode: nil, servicesGap: .allOff)))
        let two = HomePageOffer.step(
            .notOnline, slug: "maria", missing: [.services, .place], servicesGap: .noValue, mode: .clientHomes
        )
        #expect(two == .incomplete(HomePageOffer.Missing(
            items: [.services, .place], mode: .clientHomes, servicesGap: .noValue
        )))
    }

    @Test("The card names the missing items in her language's list form")
    @MainActor
    func missingText() {
        let missing = HomePageOffer.Missing(items: [.place, .hours], mode: .studio, servicesGap: nil)
        #expect(HomePageOfflineCard.missingText(missing, locale: Locale(identifier: "en")) ==
            "Still missing: your address and your hours.")
        let area = HomePageOffer.Missing(items: [.services, .place], mode: .clientHomes, servicesGap: .noValue)
        #expect(HomePageOfflineCard.missingText(area, locale: Locale(identifier: "en")) ==
            "Still missing: your services' prices and the area you cover.")
    }

    @Test("A page she took offline herself shows no card")
    func stoppedByHer() {
        #expect(!HomePageOffer.shows(.stopped, confirming: false))
    }

    @Test("No card while her page is read from the server at start: her other iPhone may have put it online (D204)")
    func noCardWhileConfirming() {
        #expect(!HomePageOffer.shows(.notOnline, confirming: true))
        #expect(HomePageOffer.shows(.notOnline, confirming: false))
    }
}
