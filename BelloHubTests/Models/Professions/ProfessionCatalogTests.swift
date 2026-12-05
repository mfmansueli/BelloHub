//
//  ProfessionCatalogTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ProfessionCatalog")
struct ProfessionCatalogTests {
    @Test("A catalog decodes with its professions in file order")
    func decodes() {
        let catalog = makeCatalog()
        #expect(catalog.localization == "en")
        #expect(catalog.professions == [.esthetician, .hair, .other])
        #expect(catalog.entry(for: .esthetician)?.categories.map(\.name) == ["Facial", "Body"])
        #expect(catalog.entry(for: .esthetician)?.category("body").name == "Body")
        #expect(catalog.entry(for: .esthetician)?.category("gone").name == "Facial", "an unknown key: the first")
        #expect(catalog.entry(for: .esthetician)?.intake == [.healthHistory, .consentForm])
    }

    @Test("A profession this version does not know is dropped, not turned into Other")
    func unknownProfession() throws {
        let json = """
        {"localization": "en", "professions": [
          {"id": "astronaut", "name": "A", "plural": "a", "tags": [], "fields": [], "intake": []},
          {"id": "other", "name": "Other", "plural": "professionals", "tags": [], "fields": [],
           "intake": ["healthHistory", "teleport"]}]}
        """
        let catalog = try ProfessionCatalog.decode(Data(json.utf8))
        #expect(catalog.professions == [.other])
        // An unknown intake item is dropped too.
        #expect(catalog.entry(for: .other)?.intake == [.healthHistory])
        #expect(catalog.status == "needs_review")
    }

    @Test("Malformed and empty files are rejected with their own error")
    func rejects() {
        #expect(throws: ProfessionCatalog.LoadError.malformed) { try ProfessionCatalog.decode(Data("nope".utf8)) }
        #expect(throws: ProfessionCatalog.LoadError.empty) {
            try ProfessionCatalog.decode(Data(#"{"localization": "en", "professions": []}"#.utf8))
        }
    }

    // MARK: - The shipped files

    @Test("Every localization has a catalog that loads from the app bundle", arguments: AppLocalization.allCases)
    func bundled(localization: AppLocalization) throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: localization)
        #expect(catalog.localization == localization.rawValue)
        #expect(catalog.professions.count == ProfessionID.allCases.count)
        for entry in catalog.entries {
            #expect(!entry.name.isEmpty && !entry.plural.isEmpty)
            #expect(!entry.categories.isEmpty, "\(entry.id) needs ready-made categories for its services")
            #expect(entry.categories.allSatisfy { !$0.name.isEmpty && $0.name.count <= 32 }, "\(entry.id) category")
            #expect(entry.fields.contains { $0.on }, "\(entry.id) needs a record field that starts on")
        }
    }

    @Test("A translation never changes behavior: keys and defaults match English",
          arguments: AppLocalization.allCases)
    func sameStructureAsEnglish(localization: AppLocalization) throws {
        let english = try ProfessionCatalog.loadBundled(localization: .en)
        let other = try ProfessionCatalog.loadBundled(localization: localization)
        for (left, right) in zip(english.entries, other.entries) {
            #expect(left.id == right.id)
            #expect(left.tags.map(\.key) == right.tags.map(\.key))
            #expect(left.fields.map(\.on) == right.fields.map(\.on))
            #expect(left.fields.map(\.tags.count) == right.fields.map(\.tags.count), "\(left.id) quick answers")
            #expect(left.reactionTags.count == right.reactionTags.count)
            #expect(left.aftercareTags.count == right.aftercareTags.count)
            #expect(left.intake == right.intake)
        }
    }

    @Test("Every profession prepares its record: quick answers on its fields, its reactions and its aftercare",
          arguments: AppLocalization.allCases)
    func quickAnswers(localization: AppLocalization) throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: localization)
        for entry in catalog.entries {
            #expect(entry.fields.contains { !$0.tags.isEmpty }, "\(entry.id) has no quick answers")
            #expect(!entry.reactionTags.isEmpty && !entry.aftercareTags.isEmpty, "\(entry.id) visit answers")
            for field in entry.fields {
                #expect(OptionNameRules.unique(field.tags) == field.tags, "\(field.key) repeats an answer")
                #expect(field.tags.allSatisfy { !$0.isEmpty && $0.count <= 32 }, "\(field.key) answer length")
            }
        }
    }

    @Test("Thirteen tiles in every language, with Other last (D181)", arguments: AppLocalization.allCases)
    func thirteenTiles(localization: AppLocalization) throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: localization)
        #expect(catalog.professions == [
            .esthetician, .hair, .lash, .nail, .makeup, .tattoo, .barber, .massage, .waxing, .braids, .injectables,
            .footcare, .other
        ])
    }

    @Test("Every profession has the same ready-made categories in every language, each named",
          arguments: AppLocalization.allCases)
    func categoriesInEveryLanguage(localization: AppLocalization) throws {
        let english = try ProfessionCatalog.loadBundled(localization: .en)
        let other = try ProfessionCatalog.loadBundled(localization: localization)
        for (left, right) in zip(english.entries, other.entries) {
            #expect(left.categories.map(\.key) == right.categories.map(\.key), "\(localization.rawValue) \(left.id)")
            let names = right.categories.map { OnboardingRules.comparisonKey($0.name) }
            #expect(!names.contains("") && Set(names).count == names.count, "\(localization.rawValue) \(left.id)")
        }
    }

    @Test("Lash and brow artist keeps the id lash, with Lashes and Brows (D181)")
    func lashAndBrows() throws {
        let catalog = try ProfessionCatalog.loadBundled(localization: .en)
        #expect(catalog.entry(for: .lash)?.categories.map(\.key) == ["lashes", "brows"])
        #expect(catalog.entry(for: .lash)?.name == "Lash and brow artist")
    }

    @Test("A catalog written before quick answers still decodes, with none")
    func withoutQuickAnswers() {
        let catalog = makeCatalog()
        #expect(catalog.entry(for: .esthetician)?.fields.allSatisfy(\.tags.isEmpty) == true)
        #expect(catalog.entry(for: .esthetician)?.reactionTags.isEmpty == true)
    }
}
