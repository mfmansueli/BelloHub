//
//  BusinessTimeZonesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D215: the business time zone is chosen from her business country's zones only, never the iPhone's.
@Suite("BusinessTimeZones")
struct BusinessTimeZonesTests {
    private let catalog = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    @Test("The list is her country's zones in order, once each; the iPhone's zone is never added")
    func countryZonesOnly() throws {
        let brazil = try #require(catalog.preset(for: "BR"))
        #expect(BusinessTimeZones.options(current: "America/Manaus", preset: brazil) == brazil.timeZones)
        let italy = try #require(catalog.preset(for: "IT"))
        #expect(BusinessTimeZones.options(current: "Europe/Rome", preset: italy) == ["Europe/Rome"])
    }

    @Test("A saved zone outside the country stays visible at the end; an unknown zone never shows")
    func savedZoneOutsideTheCountry() throws {
        let italy = try #require(catalog.preset(for: "IT"))
        #expect(BusinessTimeZones.options(current: "Europe/Lisbon", preset: italy) == ["Europe/Rome", "Europe/Lisbon"])
        #expect(BusinessTimeZones.options(current: "Not/AZone", preset: nil).isEmpty)
    }

    @Test("Choosing takes a zone of the list and refuses any other")
    func choosing() throws {
        let usa = try #require(catalog.preset(for: "US"))
        #expect(BusinessTimeZones.choosing("America/Chicago", current: "America/New_York", preset: usa)
            == "America/Chicago")
        #expect(BusinessTimeZones.choosing("Europe/Rome", current: "America/New_York", preset: usa) == nil)
    }
}
