//
//  ServiceCatalogCategoryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The shipped catalog's ready-made categories (services plan §7, D181): every suggestion names one its profession
/// has, every category has a suggestion, and brows are lash services.
@Suite("ServiceCatalog categories")
struct ServiceCatalogCategoryTests {
    private static func shipped(_ localization: AppLocalization = .en) throws -> ServiceCatalog {
        try ServiceCatalog.loadBundled(localization: localization)
    }

    @Test("Brows are not a profession of their own: they are lash services, in the Brows category (D181)")
    func browsJoinLashes() throws {
        #expect(!ProfessionID.allCases.map(\.rawValue).contains { $0.contains("brow") })
        let concepts = try Self.shipped().markets.concepts
        let lash = concepts.filter { $0.value.profession == .lash }
        #expect(lash.keys.allSatisfy { $0.hasPrefix("lash.") })
        let brows = Set(lash.filter { $0.value.category == "brows" }.keys)
        #expect(brows == [
            "lash.browDesign", "lash.browHenna", "lash.browLamination", "lash.browTint", "lash.lashBrowCombo"
        ])
        let lists = try Self.shipped().markets.markets.values.compactMap { $0.offer(for: .lash) }
        #expect(lists.allSatisfy { list in list.services.contains { brows.contains($0.key) } }, "every country")
    }

    @Test("Every service, today's or retired, names a category its profession has", arguments: AppLocalization.allCases)
    func everyCategoryExists(localization: AppLocalization) throws {
        let professions = try ProfessionCatalog.loadBundled(localization: localization)
        let markets = try Self.shipped(localization).markets
        let named = markets.concepts.map { ($0.key, $0.value.profession, $0.value.category) }
            + markets.retired.map { ($0.key, $0.value.profession, $0.value.category) }
        for (key, profession, category) in named {
            let keys = professions.entry(for: profession)?.categories.map(\.key) ?? []
            #expect(category.map(keys.contains) == true, "\(key): \(category ?? "none")")
        }
        for entry in professions.entries {
            let used = Set(markets.concepts.values.filter { $0.profession == entry.id }.compactMap(\.category))
            #expect(Set(entry.categories.map(\.key)) == used, "\(entry.id): a category no service lands in")
        }
    }
}
