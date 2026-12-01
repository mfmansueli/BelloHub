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
        #expect(HomePageOffer.shows(.notOnline))
        #expect(HomePageOffer.shows(.publishing(wasOnline: false)))
        #expect(HomePageOffer.shows(.error(.needsService, wasOnline: false)))
        #expect(HomePageOffer.shows(.error(.offline, wasOnline: false)))
    }

    @Test("Once the link works for clients the card goes away, even while a later publish runs or fails")
    func live() {
        #expect(!HomePageOffer.shows(.online))
        #expect(!HomePageOffer.shows(.paused(until: nil)))
        #expect(!HomePageOffer.shows(.blocked(.needsService)))
        #expect(!HomePageOffer.shows(.publishing(wasOnline: true)))
        #expect(!HomePageOffer.shows(.error(.offline, wasOnline: true)))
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
        #expect(!HomePageOffer.shows(.stopped))
    }
}
