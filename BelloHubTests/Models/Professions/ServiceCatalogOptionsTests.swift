//
//  ServiceCatalogOptionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The options the suggested services start with (services plan §7 "Becomes options", D183): areas, lengths and
/// session lengths, named in every language.
@Suite("ServiceCatalog options")
struct ServiceCatalogOptionsTests {
    private static func shipped(_ localization: AppLocalization = .en) throws -> ServiceCatalog {
        try ServiceCatalog.loadBundled(localization: localization)
    }

    private static func service(
        _ key: String, profession: ProfessionID, region: String = "BR", localization: AppLocalization = .en
    ) throws -> SuggestedService {
        let services = try shipped(localization).services(for: profession, region: region, categories: [])
        return try #require(services.first { $0.key == key })
    }

    @Test("Waxing and laser offer areas the client picks one or more of; a haircut offers one length")
    func areasAndLengths() throws {
        let waxing = try Self.service("esthetician.waxing", profession: .esthetician)
        #expect(waxing.options.map(\.name) == [
            "Upper lip", "Underarms", "Half legs", "Full legs", "Bikini line", "Full bikini"
        ])
        #expect(waxing.optionChoice == .oneOrMore)
        let laser = try Self.service("esthetician.laser", profession: .esthetician)
        #expect(laser.options.count == 8)
        let cut = try Self.service("hair.cut", profession: .hair, localization: .ptBR)
        #expect(cut.optionChoice == .one && cut.options.map(\.minutes) == [45, 60, 75])
        #expect(cut.options.allSatisfy { !$0.name.isEmpty && !$0.name.contains(".") }, "names, never keys")
    }

    @Test("A plain service has no options and no choice")
    func plain() throws {
        let peel = try Self.service("esthetician.peel", profession: .esthetician)
        #expect(peel.options.isEmpty && peel.optionChoice == nil)
    }

    @Test("Every option of every suggestion has a name in every language", arguments: AppLocalization.allCases)
    func namedEverywhere(localization: AppLocalization) throws {
        let catalog = try Self.shipped(localization)
        for (key, concept) in catalog.markets.concepts {
            let named = catalog.options(of: concept, region: "US")
            #expect(named.count == (concept.options ?? []).count, "\(localization.rawValue) \(key)")
            let own = catalog.names[localization.rawValue]?.options ?? [:]
            #expect((concept.options ?? []).allSatisfy { own[$0.key] != nil }, "\(localization.rawValue) \(key)")
        }
    }

    @Test("A setup suggestion keeps its options, and the saved service gets them with ids, order and the choice")
    func savedWithOptions() throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: .en), services: try Self.shipped()
        )
        var draft = makeDraft(professions: [.waxing])
        draft.regionCode = "US"
        draft.selectedServiceKeys = ["waxing.body"]
        let row = try #require(catalog.list(for: draft).row(.suggestion("waxing.body")))
        #expect(row.service.options?.count == 6 && row.service.optionChoice == .oneOrMore)
        let saved = OnboardingBuilder.build(draft: draft, catalog: catalog, now: .now)
        let service = try #require(saved.services.first)
        let options = try #require(service.options)
        #expect(options.map(\.name).first == "Underarms" && options.map(\.position) == Array(0..<6))
        #expect(Set(options.map(\.id)).count == 6 && !options.map(\.id).contains(service.id))
        #expect(service.optionChoice == .oneOrMore && ServiceOptionRules.hasOptions(service))
        #expect(service.category == "Waxing")
    }

    @Test("Editing a suggestion's time keeps its options; going back to the suggestion is no edit")
    func editsKeepOptions() throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: .en), services: try Self.shipped()
        )
        var draft = makeDraft(professions: [.hair])
        draft.regionCode = "US"
        draft.selectedServiceKeys = ["hair.cut"]
        let row = try #require(catalog.list(for: draft).row(.suggestion("hair.cut")))
        var edited = row.service
        edited.minutes = row.service.minutes + 15
        draft.store(edited, for: row)
        let now = try #require(catalog.list(for: draft).row(.suggestion("hair.cut")))
        #expect(now.service.options?.count == 3 && now.service.minutes == row.service.minutes + 15)
        edited.minutes = row.service.minutes
        draft.store(edited, for: now)
        #expect(draft.edits["hair.cut"] == nil)
    }
}
