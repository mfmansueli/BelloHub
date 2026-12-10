//
//  ServicesReadinessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The readiness list's services row gives the real reason (canvas B2, B4; D256): it counts what the rule counts.
@Suite("ServicesReadiness")
struct ServicesReadinessTests {
    private func service(
        _ name: String, price: Decimal? = nil, display: PriceDisplay = .show, on: Bool = true
    ) -> Service {
        Service(name: name, durationMinutes: 45, priceAmount: price, priceDisplay: display, isActive: on)
    }

    @Test("Four suggestions with no value: set the prices, not 'Required'")
    func noValue() {
        let readiness = ServicesReadiness(services: (1...4).map { service("S\($0)") })
        #expect(readiness.wording == .setPrices(total: 4))
        #expect(!readiness.isMet && readiness.waitsForValues)
    }

    @Test("One with a value is enough; the others are a review")
    func review() {
        let readiness = ServicesReadiness(services: [service("A", price: 60)] + (1...4).map { service("S\($0)") })
        #expect(readiness.wording == .review(total: 5, withValue: 1, waiting: 4))
        #expect(readiness.isMet)
    }

    @Test("On request and Don't show need no value (D257)")
    func noValueNeeded() {
        let readiness = ServicesReadiness(services: [service("A", display: .onRequest), service("B", display: .hide)])
        #expect(readiness.wording == .count(2))
        #expect(!readiness.waitsForValues)
    }

    @Test("No services, or all switched off, say so")
    func nothingBookable() {
        #expect(ServicesReadiness(services: []).wording == .noServices)
        #expect(ServicesReadiness(services: [service("A", price: 60, on: false)]).wording == .allOff)
    }

    @Test("A switched-off service waiting for a value is not counted as waiting")
    func offIsNotWaiting() {
        let readiness = ServicesReadiness(services: [service("A", price: 60), service("B", on: false)])
        #expect(readiness.wording == .count(1))
    }
}
