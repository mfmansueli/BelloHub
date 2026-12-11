//
//  ServicePriceLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServicePriceLine")
struct ServicePriceLineTests {
    private func makeService(_ amount: Decimal?, _ display: PriceDisplay) -> Service {
        Service(name: "Glow", durationMinutes: 60, priceAmount: amount, priceDisplay: display)
    }

    private func line(_ amount: Decimal?, _ display: PriceDisplay) -> ServicePriceLine {
        ServicePriceLine(makeService(amount, display))
    }

    private func makeWithOptions(_ display: PriceDisplay, prices: [Decimal?]) -> Service {
        var service = makeService(nil, display)
        service.options = prices.enumerated().map { index, price in
            ServiceOption(name: "Option \(index)", minutes: 15, priceAmount: price, position: index)
        }
        return service
    }

    @Test("Show price reads the amount; without one there are no price words (the chip says it)")
    func show() {
        #expect(line(70, .show) == .exact(70))
        #expect(line(nil, .show) == .none)
    }

    @Test("From reads the amount; without one there are no price words either (D256)")
    func startingFrom() {
        #expect(line(70, .startingFrom) == .startingFrom(70))
        #expect(line(nil, .startingFrom) == .none)
    }

    @Test("On request ignores the amount")
    func onRequest() {
        #expect(line(70, .onRequest) == .onRequest)
        #expect(line(nil, .onRequest) == .onRequest)
    }

    @Test("Don't show reads her own value, and only the time without one (N1)")
    func hidden() {
        #expect(line(70, .hide) == .exact(70))
        #expect(line(nil, .hide) == .none)
        #expect(ServicePriceLine(makeWithOptions(.hide, prices: [60, 40])) == .startingFrom(40))
    }

    @Test("With options it reads From the lowest option that has a value")
    func options() {
        #expect(ServicePriceLine(makeWithOptions(.show, prices: [60, nil, 40])) == .startingFrom(40))
        #expect(ServicePriceLine(makeWithOptions(.show, prices: [nil, nil])) == .none)
    }

    @Test("Where the page shows a price, it agrees with the booking page's rule")
    func agreesWithPricing() {
        for display in [PriceDisplay.show, .startingFrom, .onRequest] {
            for amount in [Decimal(25)] {
                let page = Pricing.label(amount: amount, display: display)
                switch (page, line(amount, display)) {
                case (.onRequest, .onRequest): break
                case (.exact(let one), .exact(let two)), (.startingFrom(let one), .startingFrom(let two)):
                    #expect(one == two)
                default: Issue.record("\(display) with \(amount) differs from the booking page")
                }
            }
        }
    }
}
