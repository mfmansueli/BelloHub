//
//  PricingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Pricing")
struct PricingTests {
    private func price(_ text: String) -> Decimal {
        Decimal(string: text) ?? 0
    }

    @Test("Each display mode decides what is shown, and a missing price is never invented")
    func labels() {
        #expect(Pricing.label(amount: price("120"), display: .show) == .exact(price("120")))
        #expect(Pricing.label(amount: price("120"), display: .startingFrom) == .startingFrom(price("120")))
        #expect(Pricing.label(amount: price("120"), display: .onRequest) == .onRequest)
        #expect(Pricing.label(amount: price("120"), display: .hide) == .hidden)
        #expect(Pricing.label(amount: nil, display: .show) == .hidden)
        #expect(Pricing.label(amount: nil, display: .startingFrom) == .onRequest)
    }
}
