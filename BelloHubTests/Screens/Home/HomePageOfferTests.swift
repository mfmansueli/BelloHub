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
