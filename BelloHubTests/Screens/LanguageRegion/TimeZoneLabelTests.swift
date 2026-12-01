//
//  TimeZoneLabelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SEG-1: a time zone reads in her language, its city too ("Horário da Europa Central · Rome" and "Sao Paulo" read in
/// English in every language), and the city shows only when another zone on offer has the same name.
@Suite("TimeZoneLabel")
struct TimeZoneLabelTests {
    private let catalog = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    private func label(_ identifier: String, among offered: [String], _ localization: AppLocalization) -> String {
        TimeZoneLabel.text(identifier, among: offered, locale: localization.locale)
    }

    @Test("Every region's zones read in her language, each unlike the others, with a city only to tell two apart",
          arguments: AppLocalization.allCases)
    func offeredZones(localization: AppLocalization) throws {
        try #require(!catalog.presets.isEmpty)
        let locale = localization.locale
        for preset in catalog.presets {
            // The region's zones, plus the iPhone's from elsewhere (the menu adds it).
            let offered = preset.timeZones + (preset.timeZones.contains("Europe/Rome") ? [] : ["Europe/Rome"])
            let labels = offered.map { label($0, among: offered, localization) }
            let tag = "\(localization.rawValue) \(preset.code)"
            #expect(Set(labels).count == labels.count, "\(tag): two zones read the same, \(labels)")
            for (identifier, text) in zip(offered, labels) {
                let name = try #require(TimeZoneLabel.name(identifier, locale: locale), "\(tag): \(identifier)")
                let shared = offered.contains { $0 != identifier && TimeZoneLabel.name($0, locale: locale) == name }
                let city = TimeZoneLabel.city(identifier, locale: locale)
                #expect(text == (shared ? "\(name) · \(city)" : name), "\(tag): \(identifier) reads \(text)")
                #expect(!text.contains("_"), "\(tag): \(text)")
                #expect(text.first.map { String($0) == String($0).uppercased(with: locale) } == true, "\(tag): \(text)")
            }
        }
    }

    @Test("Rome alone reads by its name; beside another zone of that name, with its city in her language")
    func rome() {
        #expect(label("Europe/Rome", among: ["Europe/Rome"], .ptBR) == "Horário da Europa Central")
        #expect(label("Europe/Rome", among: ["Europe/Rome"], .it) == "Ora dell’Europa centrale")
        #expect(label("Europe/Rome", among: ["Europe/Rome"], .de) == "Mitteleuropäische Zeit")
        let offered = ["Europe/Berlin", "Europe/Rome"]
        #expect(label("Europe/Rome", among: offered, .ptBR) == "Horário da Europa Central · Roma")
        #expect(label("Europe/Rome", among: offered, .it) == "Ora dell’Europa centrale · Roma")
        #expect(label("Europe/Rome", among: offered, .de) == "Mitteleuropäische Zeit · Rom")
        #expect(label("Europe/Berlin", among: offered, .ptBR) == "Horário da Europa Central · Berlim")
    }

    @Test("Brazil's four zones have four names, so no city; Portugal's two Western European zones show theirs")
    func brazilAndPortugal() throws {
        let brazil = try #require(catalog.preset(for: "BR")).timeZones
        let labels = brazil.map { label($0, among: brazil, .ptBR) }
        #expect(labels.allSatisfy { !$0.contains(" · ") }, "\(labels)")
        #expect(labels.first?.contains("Brasília") == true, "\(labels)")
        let portugal = try #require(catalog.preset(for: "PT")).timeZones
        #expect(label("Europe/Lisbon", among: portugal, .ptPT).hasSuffix(" · Lisboa"))
        #expect(label("Atlantic/Madeira", among: portugal, .ptPT).hasSuffix(" · Madeira"))
        #expect(!label("Atlantic/Azores", among: portugal, .ptPT).contains(" · "))
    }

    @Test("Cities come from CLDR in the reader's language, never from the identifier")
    func cities() {
        #expect(TimeZoneLabel.city("America/Sao_Paulo", locale: AppLocalization.en.locale) == "São Paulo")
        #expect(TimeZoneLabel.city("America/Sao_Paulo", locale: AppLocalization.ptBR.locale) == "São Paulo")
        #expect(TimeZoneLabel.city("Europe/Rome", locale: AppLocalization.ptBR.locale) == "Roma")
        #expect(TimeZoneLabel.city("Europe/Rome", locale: AppLocalization.de.locale) == "Rom")
        #expect(TimeZoneLabel.city("Europe/Rome", locale: AppLocalization.ar.locale) == "روما")
        #expect(TimeZoneLabel.city("Europe/Rome", locale: AppLocalization.hi.locale) == "रोम")
        #expect(TimeZoneLabel.city("Europe/Lisbon", locale: AppLocalization.tr.locale) == "Lizbon")
    }

    @Test("The four zones CLDR names from a country or a city read from the catalog, in every language",
          arguments: AppLocalization.allCases)
    func catalogNames(localization: AppLocalization) {
        let zones = ["Europe/London", "Europe/Dublin", "Europe/Istanbul", "America/Rio_Branco"]
        for zone in zones {
            let text = label(zone, among: [zone], localization)
            #expect(text == TimeZoneLabel.catalogName(zone)?.resolved(in: localization.locale))
            #expect(!text.hasPrefix("timeZone."), "\(localization.rawValue): \(zone) has no catalog name")
        }
        let wrong = [
            "Horário Reino Unido", "Hora de Reino Unido", "Heure : Royaume-Uni", "Ora Turchia", "Ora Rio Branco"
        ]
        let names = zones.map { label($0, among: [$0], localization) }
        #expect(names.allSatisfy { !wrong.contains($0) }, "\(localization.rawValue): \(names)")
    }

    @Test("A name starts with a capital, as a menu item does")
    func capital() {
        #expect(label("Europe/Madrid", among: ["Europe/Madrid"], .es) == "Hora de Europa central")
        #expect(label("Europe/Paris", among: ["Europe/Paris"], .fr) == "Heure d’Europe centrale")
    }

    @Test("A zone without a city keeps its own name; an unknown one its last part")
    func fallbacks() {
        #expect(TimeZoneLabel.city("Etc/GMT+3", locale: AppLocalization.en.locale) == "GMT+3")
        #expect(label("Not/AZone", among: ["Not/AZone"], .en) == "AZone")
    }
}
