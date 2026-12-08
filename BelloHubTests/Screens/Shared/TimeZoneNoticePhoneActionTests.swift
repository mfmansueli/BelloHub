//
//  TimeZoneNoticePhoneActionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D215 (owner, 2026-12-08): the notice saves the iPhone's zone only when it is one of her business country's;
/// otherwise it opens Language and region at the time zone row.
@Suite("TimeZoneNoticePhoneAction")
struct TimeZoneNoticePhoneActionTests {
    private let catalog = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    @Test("A Brazilian business with the iPhone in Manaus: the iPhone's zone is saved")
    func sameCountry() {
        #expect(TimeZoneNoticePhoneAction.action(
            phoneZoneID: "America/Manaus", businessRegionCode: "BR", regions: catalog
        ) == .usePhoneZone)
        #expect(TimeZoneNoticePhoneAction.action(
            phoneZoneID: "America/Chicago", businessRegionCode: "us", regions: catalog
        ) == .usePhoneZone, "the region code is read in any case")
    }

    @Test("A Brazilian business with the iPhone in Rome: she chooses in Language and region")
    func anotherCountry() {
        #expect(TimeZoneNoticePhoneAction.action(
            phoneZoneID: "Europe/Rome", businessRegionCode: "BR", regions: catalog
        ) == .chooseInLanguageRegion)
    }

    @Test("An unknown business country or an empty catalog never saves the iPhone's zone")
    func unknownCountry() {
        #expect(TimeZoneNoticePhoneAction.action(
            phoneZoneID: "Europe/Rome", businessRegionCode: nil, regions: catalog
        ) == .chooseInLanguageRegion)
        #expect(TimeZoneNoticePhoneAction.action(
            phoneZoneID: "Europe/Rome", businessRegionCode: "IT", regions: RegionCatalog(presets: [])
        ) == .chooseInLanguageRegion)
    }
}
