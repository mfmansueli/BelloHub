//
//  BookingSetupPlaceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BookingSetup.placeSummary")
struct BookingSetupPlaceTests {
    private func makeSetup(_ mode: WorkplaceMode?, area: String? = "Zona Sul") -> BookingSetup {
        var setup = BookingSetup.starter(now: TestClock.now)
        setup.workplaceMode = mode
        setup.location = BusinessLocation(street: "Rua Augusta 1200", city: "São Paulo", countryCode: "BR")
        setup.serviceArea = area
        return setup
    }

    @Test("Her place shows the address, home visits the area, both show both")
    func byMode() {
        #expect(makeSetup(nil).placeSummary.map { $0.contains("Rua Augusta") && !$0.contains("Zona Sul") } == true)
        #expect(makeSetup(.clientHomes).placeSummary == "Zona Sul")
        let both = makeSetup(.both).placeSummary ?? ""
        #expect(both.contains("Rua Augusta") && both.hasSuffix(" · Zona Sul"))
    }

    @Test("Nothing for the mode yet is nil")
    func empty() {
        #expect(makeSetup(.clientHomes, area: "").placeSummary == nil)
        #expect(makeSetup(.clientHomes, area: nil).placeSummary == nil)
    }
}
