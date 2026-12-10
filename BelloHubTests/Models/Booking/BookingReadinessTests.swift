//
//  BookingReadinessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The checklist the setup's Ready step and Booking page share (D115).
@Suite("BookingReadiness")
struct BookingReadinessTests {
    private let address = BusinessLocation(street: "Rua Augusta 1200", city: "São Paulo", countryCode: "BR")

    private func setup(_ mode: WorkplaceMode?, address: Bool = false, area: String? = nil) -> BookingSetup {
        var setup = BookingSetup.starter(now: TestClock.now)
        setup.workplaceMode = mode
        setup.location = address ? self.address : nil
        setup.serviceArea = area
        return setup
    }

    @Test("A fresh setup: link, place and services missing, hours to check")
    func fresh() {
        let readiness = BookingReadiness.evaluate(
            slug: nil, setup: setup(nil), activeServices: 0, hoursAreStarter: true
        )
        #expect(readiness.entries.map(\.item) == [.link, .place, .services, .hours])
        #expect(readiness.state(of: .link) == .missing)
        #expect(readiness.state(of: .place) == .missing)
        #expect(readiness.state(of: .services) == .missing)
        #expect(readiness.state(of: .hours) == .attention)
        #expect(!readiness.canGoOnline)
    }

    @Test("A link, her place and a service are enough to go online; suggested hours never block (D215)")
    func ready() {
        let readiness = BookingReadiness.evaluate(
            slug: "maria-beauty", setup: setup(.studio, address: true), activeServices: 1, hoursAreStarter: true
        )
        #expect(readiness.canGoOnline)
        #expect(readiness.state(of: .link) == .done)
    }

    @Test("A taken suggestion or an invalid link is missing; checking or offline is not")
    func linkStates() {
        #expect(BookingReadiness.linkState(slug: "maria", check: .taken) == .missing)
        #expect(BookingReadiness.linkState(slug: "-x", check: .available) == .missing)
        #expect(BookingReadiness.linkState(slug: "maria", check: .checking) == .done)
        #expect(BookingReadiness.linkState(slug: "maria", check: .unknown) == .done)
    }

    @Test("Where she sees clients follows her mode, chosen, and is required (D215)")
    func place() {
        #expect(BookingReadiness.placeState(setup(nil, address: true)) == .missing)
        #expect(BookingReadiness.placeState(setup(.studio, address: true)) == .done)
        #expect(BookingReadiness.placeState(setup(.studio, area: "Centro")) == .missing)
        #expect(BookingReadiness.placeState(setup(.clientHomes, area: "Centro")) == .done)
        #expect(BookingReadiness.placeState(setup(.clientHomes, address: true)) == .missing)
        #expect(BookingReadiness.placeState(setup(.both, area: "Centro")) == .missing)
        #expect(BookingReadiness.placeState(setup(.both, address: true)) == .done)
    }

    @Test("A week with no bookable day is missing, not just to check")
    func hoursMissing() {
        let readiness = BookingReadiness.evaluate(
            slug: "ana", setup: setup(.studio, address: true), activeServices: 1, hoursAreStarter: true,
            hasBookableDay: false
        )
        #expect(readiness.state(of: .hours) == .missing)
        #expect(!readiness.canGoOnline)
    }

    @Test("The WhatsApp row is listed only when asked, and is optional")
    func whatsApp() {
        let with = BookingReadiness.evaluate(
            slug: "ana", setup: setup(.clientHomes, area: "Centro"), activeServices: 1, hoursAreStarter: false,
            whatsAppShown: false
        )
        #expect(with.state(of: .whatsApp) == .open)
        #expect(with.canGoOnline)
        let without = BookingReadiness.evaluate(
            slug: "ana", setup: setup(nil), activeServices: 1, hoursAreStarter: false
        )
        #expect(without.state(of: .whatsApp) == nil)
    }

    @Test("It agrees with the publisher's own rule")
    func agreesWithPublisher() {
        for slug in [nil, "ana"] {
            for count in [0, 1] {
                for hasPlace in [false, true] {
                    var inputs = makePublishInputs(slug: slug)
                    inputs.setup = setup(.studio, address: hasPlace)
                    inputs.setup.slug = slug
                    inputs.services = count == 0 ? [] : Array(inputs.services.filter(\.isActive).prefix(1))
                    let readiness = BookingReadiness.evaluate(
                        slug: slug, setup: inputs.setup, activeServices: count, hoursAreStarter: true
                    )
                    #expect(readiness.canGoOnline == (PublishPayloads.blocker(inputs) == nil))
                }
            }
        }
    }
}
