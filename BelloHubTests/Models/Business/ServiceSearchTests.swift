//
//  ServiceSearchTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceSearch")
struct ServiceSearchTests {
    private func makeLaser() -> Service {
        Service(
            name: "Laser hair removal", category: "Hair removal", durationMinutes: 15,
            options: [ServiceOption(name: "Underarm", minutes: 15), ServiceOption(name: "Upper lip", minutes: 10)]
        )
    }

    @Test("The search shows from eight services, as on the booking page")
    func threshold() {
        #expect(!ServiceSearch.showsSearch(serviceCount: 7))
        #expect(ServiceSearch.showsSearch(serviceCount: 8))
    }

    @Test("A word matches the name, the category or an option, ignoring case and accents")
    func matches() {
        let laser = makeLaser()
        #expect(ServiceSearch.matches(laser, query: "laser"))
        #expect(ServiceSearch.matches(laser, query: "HAIR REMOVAL"))
        #expect(ServiceSearch.matches(laser, query: "underárm"))
        #expect(!ServiceSearch.matches(laser, query: "facial"))
        #expect(ServiceSearch.matches(laser, query: "  "))
    }

    @Test("Filtering keeps the order given")
    func filter() {
        let facial = Service(name: "Facial", durationMinutes: 60)
        let laser = makeLaser()
        #expect(ServiceSearch.filter([laser, facial], query: "lip").map(\.name) == ["Laser hair removal"])
        #expect(ServiceSearch.filter([laser, facial], query: "").count == 2)
    }
}
