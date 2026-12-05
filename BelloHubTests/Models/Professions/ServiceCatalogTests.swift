//
//  ServiceCatalogTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceCatalog")
struct ServiceCatalogTests {
    // MARK: - Fallbacks

    @Test("The country decides which services and for how long; the language decides the words")
    func countryAndLanguage() {
        let english = makeServiceCatalog()
        let portuguese = makeServiceCatalog(localization: .ptBR)
        func list(_ catalog: ServiceCatalog, _ region: String) -> [SuggestedService] {
            catalog.services(for: .esthetician, region: region, categories: makeCatalog().entries[0].categories)
        }
        #expect(list(english, "BR").map(\.key) == list(portuguese, "BR").map(\.key))
        #expect(list(english, "BR").map(\.minutes) == [60, 45, 30])
        #expect(list(english, "US").map(\.minutes) == [75, 35, 45])
        #expect(list(english, "BR").first?.name == "Glow Facial")
        #expect(list(portuguese, "BR").first?.name == "Limpeza de pele")
    }

    @Test("A country the catalog does not know reads the one closest to the language, always the same")
    func unknownCountry() {
        #expect(makeServiceCatalog().region(for: "NL") == "US")
        #expect(makeServiceCatalog(localization: .ptBR).region(for: "AO") == "BR")
        #expect(makeServiceCatalog(localization: .hi).region(for: nil) == "US")
        #expect(makeServiceCatalog().services(for: .hair, region: "NL", categories: []).map(\.minutes) == [60])
        #expect(makeServiceCatalog().services(for: .lash, region: "BR", categories: []).isEmpty)
    }

    @Test("A word a language misses reads the country's own language, then English; a country can have its own word")
    func missingWord() {
        let portuguese = makeServiceCatalog(localization: .ptBR)
        #expect(portuguese.name(of: "est.mask", region: "US") == "Mask")
        #expect(makeServiceCatalog(localization: .hi).name(of: "est.glow", region: "BR") == "Limpeza de pele")
        #expect(makeServiceCatalog(localization: .hi).name(of: "est.mask", region: "BR") == "Mask")
        #expect(makeServiceCatalog().name(of: "est.peel", region: "US") == "Acid Peel")
        #expect(makeServiceCatalog().name(of: "est.peel", region: "BR") == "Chemical Peel")
        #expect(portuguese.name(of: "est.invented", region: "BR") == nil)
        #expect(portuguese.sharedName(of: "other.cut") == "Corte de barbearia")
        #expect(makeServiceCatalog(localization: .hi).sharedName(of: "other.cut") == "Barber Cut")
    }

    @Test("A service lands in its category; one that names none, or one the profession lacks, lands in the first")
    func categories() throws {
        let facial = makeCatalog().entries[0].categories
        let services = makeServiceCatalog().services(for: .esthetician, region: "US", categories: facial)
        #expect(services.map(\.categoryKey) == ["face", "body", "face"])
        #expect(services.map(\.category) == ["Facial", "Body", "Facial"])
        let hair = makeServiceCatalog().services(for: .esthetician, region: "US", categories: [
            ServiceCategorySuggestion(key: "cut", name: "Hair")
        ])
        #expect(hair.map(\.category) == ["Hair", "Hair", "Hair"])
        #expect(makeServiceCatalog().services(for: .esthetician, region: "US", categories: []).map(\.category)
            == ["", "", ""])
    }

    @Test("Earlier keys: an alias is today's key, a retired one keeps its words, an invented one is nothing")
    func earlierKeys() {
        let catalog = makeServiceCatalog()
        let facial = makeCatalog().entries[0].categories
        #expect(catalog.currentKey("est.old") == "est.glow" && catalog.currentKey("est.peel") == "est.peel")
        #expect(catalog.profession(of: "est.gone") == .esthetician && catalog.profession(of: "x") == nil)
        #expect(catalog.profession(of: "est.old") == .esthetician)
        #expect(catalog.earlierService("est.gone", region: "BR", categories: facial)?.minutes == 50)
        #expect(catalog.earlierService("est.consult", region: "US", categories: facial)?.minutes == 30)
        #expect(catalog.earlierService("est.mask", region: "BR", categories: facial) == nil, "never suggested before")
        let alias = catalog.earlierService("est.talk", region: "US", categories: facial)
        #expect(alias?.name == "First Talk" && alias?.minutes == 20, "its own words and time, not today's")
        #expect(catalog.earlierMinutes(of: "est.mask") == nil && catalog.earlierMinutes(of: "est.gone") == 50)
    }

    // MARK: - The shipped files

    private static func shipped(_ localization: AppLocalization = .en) throws -> ServiceCatalog {
        try ServiceCatalog.loadBundled(localization: localization)
    }

    @Test("Twenty-four countries, thirteen professions, six to twelve services each, each once per list")
    func exactMembership() throws {
        let catalog = try Self.shipped()
        let regions = try RegionCatalog.loadBundled()
        #expect(Set(catalog.markets.markets.keys) == Set(regions.presets.map(\.code)))
        var total = 0
        for (region, market) in catalog.markets.markets {
            #expect(Set(market.professions.keys) == Set(ProfessionID.allCases.map(\.rawValue)), "\(region)")
            for profession in ProfessionID.allCases {
                let offer = try #require(market.offer(for: profession))
                let keys = offer.services.map(\.key)
                #expect((6...12).contains(keys.count) && Set(keys).count == keys.count, "\(region) \(profession)")
                #expect(Set(offer.selected).isSubset(of: keys) && (1...2).contains(offer.selected.count))
                #expect(keys.allSatisfy { catalog.markets.concepts[$0]?.profession == profession })
                #expect(offer.services.allSatisfy { (5...480).contains($0.minutes) })
                total += keys.count
            }
        }
        #expect(total >= 24 * 13 * 6)
        let other = catalog.markets.markets.values.flatMap { $0.offer(for: .other)?.services ?? [] }
        #expect(other.count == 144)
    }

    @Test("One market says the same in every language: keys, order, minutes, follow-up, photos, options, chosen",
          arguments: AppLocalization.allCases)
    func languageNeverChangesTheMarket(localization: AppLocalization) throws {
        let english = try Self.shipped()
        let other = try Self.shipped(localization)
        // Only the words may change: the names of the services and of their options.
        func wordless(_ services: [SuggestedService]) -> [SuggestedService] {
            services.map { service in
                var plain = service.named("")
                plain.options = service.options.map { SuggestedOption(key: $0.key, name: "", minutes: $0.minutes) }
                return plain
            }
        }
        for region in english.markets.markets.keys {
            for profession in ProfessionID.allCases {
                let left = english.services(for: profession, region: region, categories: [])
                let right = other.services(for: profession, region: region, categories: [])
                #expect(wordless(left) == wordless(right), "\(region) \(profession)")
            }
        }
    }

    @Test("Every service has a name in every language, of at most 48 characters", arguments: AppLocalization.allCases)
    func everyName(localization: AppLocalization) throws {
        let catalog = try Self.shipped(localization)
        let names = try #require(catalog.names[localization.rawValue])
        #expect(catalog.names.count == AppLocalization.allCases.count)
        #expect(Set(names.names.keys) == Set(catalog.markets.concepts.keys))
        let earlier = Set(catalog.markets.retired.keys).union(catalog.markets.aliases.keys)
        #expect(Set(names.retired.keys) == earlier)
        let all = [names.names, names.sharedNames, names.retired] + Array(names.regional.values)
        for (key, name) in all.joined() {
            #expect(OnboardingRules.cleaned(name) == name && !name.isEmpty && name.count <= 48, "\(key): \(name)")
        }
    }

    @Test("Two professions never show the same name twice, in any country and language",
          arguments: AppLocalization.allCases)
    func noTwins(localization: AppLocalization) throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: localization),
            services: try Self.shipped(localization)
        )
        for region in catalog.services.markets.markets.keys {
            let menu = ServiceMenu(professions: ProfessionID.allCases, regionCode: region, catalog: catalog)
            let names = menu.services.map { OnboardingRules.comparisonKey($0.name) }
            #expect(Set(names).count == names.count, "\(region) \(localization.rawValue)")
        }
    }

    /// The boards were approved with six rows per list; the services of the services plan (body and hair removal for
    /// estheticians, brows for lash artists, D181) come after them.
    @Test("The approved boards: names, minutes, order and what starts chosen", arguments: ServiceBoards.all)
    func boards(board: ServiceBoards.Board) throws {
        let services = try Self.shipped(board.localization)
            .services(for: board.profession, region: board.region, categories: [])
            .prefix(board.rows.count)
        #expect(services.map(\.name) == board.rows.map(\.name))
        #expect(services.map(\.minutes) == board.rows.map(\.minutes))
        #expect(Set(services.filter(\.selected).map(\.key)) == board.chosen)
    }

    @Test("Countries with one language differ where their trade does; the language alone changes no list")
    func sharedLanguages() throws {
        let british = try Self.shipped(.enGB)
        #expect(british.name(of: "hair.rootColor", region: "GB") == "Root Colour")
        #expect(british.name(of: "hair.rootColor", region: "AU") == "Regrowth Colour")
        let latin = try Self.shipped(.es419)
        #expect(latin.name(of: "nail.gel", region: "CO") != latin.name(of: "nail.gel", region: "AR"))
        #expect(latin.name(of: "hair.cut", region: "AR") == "Corte de pelo")
        let german = try Self.shipped(.de)
        #expect(german.name(of: "massage.reflex", region: "CH")?.contains("ss") == true)
        #expect(german.name(of: "massage.reflex", region: "DE")?.contains("ß") == true)
        let portuguese = try Self.shipped(.ptPT)
        #expect(portuguese.name(of: "lash.classic", region: "PT")?.contains("pestanas") == true)
        func keys(_ region: String) -> [String] {
            portuguese.services(for: .nail, region: region, categories: []).map(\.key)
        }
        #expect(keys("PT") != keys("BR"), "Portugal has its own list")
    }

    @Test("Brazil and the United States read in Hindi and Arabic have names in those scripts",
          arguments: [(AppLocalization.hi, 0x0900...0x097F), (.ar, 0x0600...0x06FF)])
    func scripts(localization: AppLocalization, block: ClosedRange<Int>) throws {
        let catalog = try Self.shipped(localization)
        for region in ["BR", "US", "IN", "SA", "AE"] {
            for profession in ProfessionID.allCases {
                for service in catalog.services(for: profession, region: region, categories: []) {
                    #expect(
                        service.name.unicodeScalars.contains { block.contains(Int($0.value)) },
                        "\(region) \(service.key): \(service.name)"
                    )
                }
            }
        }
    }

    @Test("Follow-up weeks and photo reminders exist only where they came from before; nothing is guessed")
    func carriedSettings() throws {
        let concepts = try Self.shipped().markets.concepts
        #expect(concepts["hair.cut"]?.followUpWeeks == 6 && concepts["esthetician.deep"]?.photos == true)
        for (key, concept) in concepts where concept.earlierMinutes == nil {
            #expect(concept.followUpWeeks == nil && !concept.photos, "\(key)")
        }
    }

    @Test("Techniques that are not the same service have keys and names of their own, in every language", arguments: [
        ["lash.classic", "lash.hybrid", "lash.volume", "lash.classicFill", "lash.volumeFill", "lash.removal"],
        ["lash.lift", "lash.liftTint"],
        ["hair.rootColor", "hair.fullColor", "hair.fullHighlights"],
        ["nail.acrylicSet", "nail.fiberSet", "nail.builderOverlay", "nail.softGelExtensions"],
        ["nail.acrylicSet", "nail.acrylicFill"],
        ["nail.fiberSet", "nail.fiberFill"],
        ["tattoo.browTouchup", "tattoo.browColorBoost"],
        ["massage.deep", "massage.lymph", "massage.muscleRelease", "massage.swedish"],
        ["makeup.event", "makeup.bridal", "makeup.bridalTrial"]
    ])
    func techniquesStayApart(keys: [String]) throws {
        for localization in AppLocalization.allCases {
            let catalog = try Self.shipped(localization)
            let names = keys.compactMap { catalog.names[localization.rawValue]?.names[$0] }
            #expect(names.count == keys.count && Set(names).count == keys.count, "\(localization.rawValue): \(names)")
        }
    }

    @Test("Names are generic: no brand, device, trademark sign or medicine", arguments: AppLocalization.allCases)
    func genericNames(localization: AppLocalization) throws {
        let names = try #require(try Self.shipped(localization).names[localization.rawValue])
        let refused = ["®", "™", "hydrafacial", "botox", "dermapen", "dysport", "olaplex", "ozempic", "juvederm"]
        for (key, name) in ([names.names, names.sharedNames] + Array(names.regional.values)).joined() {
            #expect(!refused.contains { name.lowercased().contains($0) }, "\(key): \(name)")
        }
    }

    @Test("The bundled lists hold no source, link or ranking: where they came from is in the plan, outside the app")
    func noSourcesInTheApp() throws {
        let files = ["service-markets"] + AppLocalization.allCases.map { "service-names-\($0.rawValue)" }
        for name in files {
            let url = try #require(Bundle.main.url(forResource: name, withExtension: "json"))
            let text = try String(contentsOf: url, encoding: .utf8).lowercased()
            for word in ["http", "www.", "\"source", "ranking", "bestseller", "best-seller"] {
                #expect(!text.contains(word), "\(name) holds \(word)")
            }
        }
    }

    @Test("A key is a service of today, an alias or retired, never two of them")
    func keysAreNeverUsedAgain() throws {
        let markets = try Self.shipped().markets
        let concepts = Set(markets.concepts.keys)
        #expect(concepts.isDisjoint(with: markets.retired.keys) && concepts.isDisjoint(with: markets.aliases.keys))
        #expect(Set(markets.retired.keys).isDisjoint(with: markets.aliases.keys))
        #expect(markets.aliases.values.allSatisfy { concepts.contains($0.key) })
    }

    @Test("Every language has a country to fall back to")
    func fallbacks() throws {
        for localization in AppLocalization.allCases {
            let catalog = try Self.shipped(localization)
            let region = catalog.region(for: "NL")
            #expect(catalog.markets.markets[region] != nil)
        }
    }
}
