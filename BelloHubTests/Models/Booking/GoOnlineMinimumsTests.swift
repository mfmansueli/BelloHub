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
        var hidden = noPrice
        hidden.priceDisplay = .hide
        #expect(GoOnlineMinimums.bookable([noPrice, noTime]).isEmpty)
        #expect(GoOnlineMinimums.bookable([onRequest]).map(\.id) == [onRequest.id])
        // D257: "Don't show" needs no value.
        #expect(GoOnlineMinimums.bookable([hidden]).map(\.id) == [hidden.id])
    }

    @Test("The services row says why none can be booked")
    func servicesGap() {
        var waiting = makeService(name: "Brows")
        waiting.priceAmount = nil
        var off = makeService(name: "Lashes")
        off.priceAmount = 50
        off.isActive = false
        var priced = off
        priced.isActive = true
        #expect(GoOnlineMinimums.servicesGap([]) == .noServices)
        #expect(GoOnlineMinimums.servicesGap([off]) == .allOff)
        #expect(GoOnlineMinimums.servicesGap([waiting, off]) == .noValue)
        #expect(GoOnlineMinimums.servicesGap([waiting, priced]) == nil)
    }

    @Test("A service with options counts by its options: a priced option and their minutes, as the page lists it")
    func servicesWithOptions() {
        // Options carry the time and price (D183): the service's own fields may be empty, as a list reads "from".
        let priced = Service(name: "Laser", durationMinutes: 0, options: [
            ServiceOption(name: "Underarm", minutes: 15, priceAmount: 60, position: 0),
            ServiceOption(name: "Upper lip", minutes: 10, position: 1)
        ])
        var unpriced = priced
        unpriced.priceAmount = 80
        unpriced.options = priced.options?.map { var option = $0; option.priceAmount = nil; return option }
        var onRequest = unpriced
        onRequest.priceDisplay = .onRequest
        var noMinutes = priced
        noMinutes.options = priced.options?.map { var option = $0; option.minutes = 0; return option }
        let counted = GoOnlineMinimums.bookable([priced, unpriced, onRequest, noMinutes])
        #expect(counted.map(\.id) == [priced.id, onRequest.id])
        // Her own amount on a service whose options have none is not what the page shows: it shows no price.
        #expect(ServiceOptionRules.priceLabel(unpriced) == .hidden)
    }

    @Test("What the setup saves: a suggestion counts once she typed its price; with options, once an option has one")
    func fromTheSetup() throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: .en),
            services: try ServiceCatalog.loadBundled(localization: .en)
        )
        var draft = makeDraft(professions: [.esthetician])
        draft.selectedServiceKeys = ["esthetician.deep", "esthetician.hydra", "esthetician.waxing", "esthetician.laser"]
        let list = catalog.list(for: draft)
        var names: [String: String] = [:]
        for key in draft.selectedServiceKeys {
            let row = try #require(list.row(.suggestion(key)))
            names[key] = row.service.name
            guard key == "esthetician.hydra" || key == "esthetician.waxing" else { continue }
            var typed = row.service
            typed.priceAmount = 150
            draft.store(typed, for: row)
        }
        let services = OnboardingBuilder.build(draft: draft, catalog: catalog, now: TestClock.now).services
        func saved(_ key: String) throws -> Service {
            try #require(services.first { $0.name == names[key] })
        }
        let untouched = try saved("esthetician.deep")
        let typed = try saved("esthetician.hydra")
        let areas = try saved("esthetician.waxing")
        let areasUntouched = try saved("esthetician.laser")

        #expect(services.allSatisfy { $0.isActive && GoOnlineMinimums.hasDuration($0) })
        // The setup asks no price: a suggestion she only switched on has none.
        #expect(untouched.priceAmount == nil && !GoOnlineMinimums.hasPrice(untouched))
        #expect(GoOnlineMinimums.hasPrice(typed))
        // With options the setup keeps her one price on the service, and its options have none: the page shows none.
        #expect(ServiceOptionRules.hasOptions(areas) && areas.priceAmount == 150)
        #expect(areas.options?.allSatisfy { $0.priceAmount == nil } == true)
        #expect(!GoOnlineMinimums.hasPrice(areas) && !GoOnlineMinimums.hasPrice(areasUntouched))
        #expect(GoOnlineMinimums.bookable(services).map(\.id) == [typed.id])

        var pricedOption = areas
        pricedOption.options?[0].priceAmount = 40
        #expect(GoOnlineMinimums.hasPrice(pricedOption))
    }

    @Test("Every service the rule counts goes on the page with a price or price on request, unless she hides it")
    func publisherAgrees() {
        let options = [
            ServiceOption(name: "Short", minutes: 45, priceAmount: 70, position: 0),
            ServiceOption(name: "Long", minutes: 75, position: 1)
        ]
        var plain = makeService(name: "Brows")
        plain.priceAmount = 50
        var from = makeService(name: "Cut")
        from.durationMinutes = 0
        from.options = options
        var onRequest = makeService(name: "Peel")
        onRequest.priceDisplay = .onRequest
        let counted = GoOnlineMinimums.bookable([plain, from, onRequest])
        #expect(counted.count == 3)
        let published = PublishPayloads.publishedServices(counted)
        #expect(published.allSatisfy { $0.price != nil && $0.durationMinutes > 0 })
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
        #expect(HomePageOffer.step(.notOnline, slug: "ana", missing: [.place], mode: .studio) == .incomplete(
            HomePageOffer.Missing(items: [.place], mode: .studio, servicesGap: nil)
        ))
        #expect(HomePageOffer.step(.notOnline, slug: "ana", missing: []) == .goOnline)
        #expect(HomePageOffer.step(.notOnline, slug: nil, missing: [.link]) == .needsLink)
    }
}
