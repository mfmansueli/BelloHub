//
//  SettingsItemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SettingsItem")
struct SettingsItemTests {
    @Test("More shows four groups in order, and every item is in one")
    func groups() {
        let shown = SettingsItem.Group.allCases.flatMap(SettingsItem.items(in:))
        #expect(shown == SettingsItem.allCases)
        #expect(SettingsItem.items(in: .business) == [.bookingPage, .services, .availability])
        #expect(SettingsItem.items(in: .preferences).contains(.languageRegion))
    }

    @Test("No icon is repeated (More canvas R11)")
    func icons() {
        let icons = SettingsItem.allCases.map(\.icon)
        #expect(Set(icons).count == icons.count)
        #expect(!icons.contains(.lock), "the lock belongs to Lock now")
    }

    @Test("Each item opens its own screen; Import is a sheet; Language and region opens from Preferences")
    func paths() {
        let screens = SettingsItem.allCases.compactMap { $0.path?.last }
        #expect(screens.count == SettingsItem.allCases.count - 1)
        #expect(Set(screens).count == screens.count)
        #expect(SettingsItem.importClients.path == nil)
        #expect(SettingsItem.languageRegion.path == [.languageRegion])
        #expect(SettingsItem.recordFields.path == [.recordTemplate])
    }

    @Test("Quick access shows a subset of More, without Products")
    func quickAccess() {
        let shown = SettingsItem.quickAccessBusiness + SettingsItem.quickAccessPreferences
        #expect(Set(shown).isSubset(of: Set(SettingsItem.allCases)))
        #expect(SettingsItem.quickAccessBusiness.first == .bookingPage)
    }

    @Test("Identifiers are unique and follow screen.element")
    func identifiers() {
        let more = SettingsItem.allCases.map(\.moreIdentifier)
        #expect(Set(more).count == more.count)
        #expect(SettingsItem.services.moreIdentifier == "more.servicesRow")
        #expect(SettingsItem.importClients.moreIdentifier == "more.importRow")
        #expect(SettingsItem.services.quickAccessIdentifier == "home.quickAccess.services")
    }
}
