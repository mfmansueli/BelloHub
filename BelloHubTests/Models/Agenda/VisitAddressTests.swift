//
//  VisitAddressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D236: how a home visit's address reads, what the map apps search for, and which of two addresses wins.
@Suite("VisitAddress")
struct VisitAddressTests {
    private func makeAddress(
        country: String = "BR", postal: String? = "01310-100", at minutes: Double? = 0
    ) -> VisitAddress {
        VisitAddress(
            country: country, street: "Rua das Flores 120", extra: "apto 42", area: "Jardins", city: "São Paulo",
            postal: postal, directions: "Blue gate",
            submittedAt: minutes.map { TestClock.now.addingTimeInterval($0 * 60) }
        )
    }

    @Test("Street and apartment, neighbourhood, then city and postal code in the region's order")
    func lines() {
        #expect(makeAddress().lines == ["Rua das Flores 120, apto 42", "Jardins", "São Paulo 01310-100"])
        #expect(makeAddress(country: "PT", postal: "1000-001").lines.last == "1000-001 São Paulo")
        #expect(makeAddress(postal: nil).lines.last == "São Paulo")
    }

    @Test("The map search names the country in English, so the right country wins; the directions stay out")
    func mapQuery() {
        #expect(makeAddress().mapQuery == "Rua das Flores 120, apto 42, Jardins, São Paulo 01310-100, Brazil")
    }

    @Test("A newer address replaces an older one; one without a time never replaces")
    func newer() {
        #expect(makeAddress(at: 5).isNewer(than: makeAddress(at: 0)))
        #expect(!makeAddress(at: 0).isNewer(than: makeAddress(at: 5)))
        #expect(makeAddress(at: nil).isNewer(than: nil))
        #expect(!makeAddress(at: nil).isNewer(than: makeAddress(at: 0)))
        #expect(makeAddress(at: 0).isNewer(than: makeAddress(at: nil)))
    }
}
