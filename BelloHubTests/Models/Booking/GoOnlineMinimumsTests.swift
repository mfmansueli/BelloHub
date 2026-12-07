//
//  GoOnlineMinimumsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D215: what a booking page needs before it first goes online, and the order Go online opens the missing items.
@Suite("GoOnlineMinimums")
struct GoOnlineMinimumsTests {
    private func missing(_ change: (inout PublishInputs) -> Void) -> [GoOnlineMinimums.Item] {
        var inputs = makePublishInputs()
        change(&inputs)
        return GoOnlineMinimums.missing(inputs)
    }

    @Test("A complete page misses nothing")
    func complete() {
        #expect(missing { _ in }.isEmpty)
    }

    @Test("Each required item, alone")
    func eachItem() {
        #expect(missing { $0.profile.displayName = " "; $0.profile.businessName = "" } == [.name])
        #expect(missing { $0.profile.displayName = ""; $0.profile.businessName = "Studio Ana" }.isEmpty)
        #expect(missing { $0.setup.slug = nil } == [.link])
        #expect(missing { $0.services = $0.services.map { var off = $0; off.isActive = false; return off } }
            == [.services])
        #expect(missing { $0.availability.weekly = [] } == [.hours])
        #expect(missing { $0.setup.location = nil } == [.place])
        #expect(missing { $0.setup.workplaceMode = nil } == [.place])
    }

    @Test("Own place needs the address; home visits need the area; both need the address")
    func placeByMode() {
        #expect(missing { $0.setup.workplaceMode = .clientHomes; $0.setup.serviceArea = nil } == [.place])
        #expect(missing { $0.setup.workplaceMode = .clientHomes; $0.setup.serviceArea = "Pinheiros" }.isEmpty)
        #expect(missing { $0.setup.workplaceMode = .both; $0.setup.location = nil; $0.setup.serviceArea = "Pinheiros" }
            == [.place])
    }

    @Test("A service counts with a time and a price, or price on request")
    func bookableService() {
        var noPrice = makeService(name: "Brows")
        noPrice.priceAmount = nil
        noPrice.priceDisplay = .show
        var onRequest = noPrice
        onRequest.priceDisplay = .onRequest
        var noTime = makeService(name: "Lashes")
        noTime.priceAmount = 80
        noTime.durationMinutes = 0
        #expect(GoOnlineMinimums.bookable([noPrice, noTime]).isEmpty)
        #expect(GoOnlineMinimums.bookable([onRequest]).map(\.id) == [onRequest.id])
    }

    @Test("Missing items come in the order Go online opens them")
    func order() {
        let all = missing {
            $0.profile.displayName = ""
            $0.profile.businessName = ""
            $0.setup.slug = nil
            $0.services = []
            $0.availability.weekly = []
            $0.setup.workplaceMode = nil
        }
        #expect(all == [.name, .link, .services, .hours, .place])
    }

    @Test("The publisher holds back a first publish with an item missing, never a page that exists")
    func publisherBackstop() {
        var inputs = makePublishInputs()
        inputs.setup.location = nil
        #expect(PublishPayloads.blocker(inputs) == .incomplete)
        #expect(PublishPayloads.blocker(inputs, pageExists: true) == nil)
    }

    @Test("Home offers to finish the page instead of Go online while something is missing")
    func homeOffer() {
        #expect(HomePageOffer.step(.notOnline, slug: "ana", missing: [.place]) == .incomplete)
        #expect(HomePageOffer.step(.notOnline, slug: "ana", missing: []) == .goOnline)
        #expect(HomePageOffer.step(.notOnline, slug: nil, missing: [.link]) == .needsLink)
    }
}
