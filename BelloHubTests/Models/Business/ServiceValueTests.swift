//
//  ServiceValueTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D256–D258: which services wait for a value, and which ones her page lists.
@Suite("ServiceValue")
struct ServiceValueTests {
    private func makeService(_ display: PriceDisplay, price: Decimal? = nil, active: Bool = true) -> Service {
        Service(name: "Brows", durationMinutes: 30, priceAmount: price, priceDisplay: display, isActive: active)
    }

    private func makeOptions(_ prices: [Decimal?]) -> [ServiceOption] {
        prices.enumerated().map { ServiceOption(name: "Area \($0.offset)", minutes: 15, priceAmount: $0.element,
                                                 position: $0.offset) }
    }

    @Test("Show and From need a value; On request and Don't show need none")
    func byMode() {
        #expect(ServiceValue.isMissing(makeService(.show)))
        #expect(ServiceValue.isMissing(makeService(.startingFrom)))
        #expect(!ServiceValue.isMissing(makeService(.onRequest)))
        #expect(!ServiceValue.isMissing(makeService(.hide)))
        #expect(!ServiceValue.isMissing(makeService(.show, price: 60)))
        #expect(!ServiceValue.isMissing(makeService(.show, price: 0)), "zero is a value she typed")
    }

    @Test("With options one option with a value is enough, and the service's own amount does not count")
    func withOptions() {
        var service = makeService(.show, price: 80)
        service.options = makeOptions([nil, nil])
        #expect(ServiceValue.isMissing(service))
        service.options = makeOptions([nil, 40])
        #expect(!ServiceValue.isMissing(service))
        let options = makeOptions([nil, 40])
        #expect(ServiceValue.isMissing(options[0], display: .show))
        #expect(!ServiceValue.isMissing(options[1], display: .show))
        #expect(!ServiceValue.isMissing(options[0], display: .onRequest))
    }

    @Test("Her page lists a switched-on service with what its mode needs")
    func listed() {
        #expect(ServiceValue.isListed(makeService(.show, price: 60)))
        #expect(ServiceValue.isListed(makeService(.hide)))
        #expect(!ServiceValue.isListed(makeService(.show)))
        #expect(!ServiceValue.isListed(makeService(.onRequest, active: false)))
    }

    @Test("Set prices lists the switched-on services with no value, in her order")
    func waiting() {
        var first = makeService(.show)
        first.position = 1
        var second = makeService(.startingFrom)
        second.position = 0
        let off = makeService(.show, active: false)
        let priced = makeService(.show, price: 50)
        #expect(ServiceValue.waiting([first, off, priced, second]).map(\.id) == [second.id, first.id])
    }

    @Test("The publisher leaves a service with no value off the page; with none left the page takes no bookings")
    func publisher() {
        let valued = makeService(.show, price: 60)
        let waiting = makeService(.show)
        #expect(PublishPayloads.offeredServices([valued, waiting]).map(\.id) == [valued.id])
        let inputs = makePublishInputs(services: [waiting])
        #expect(PublishPayloads.closedReason(inputs) == .needsService)
    }
}
