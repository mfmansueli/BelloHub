//
//  OnboardingCategoryBlocksTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnboardingCategoryBlocks")
struct OnboardingCategoryBlocksTests {
    private let categories = [
        ServiceCategorySuggestion(key: "face", name: "Face"), ServiceCategorySuggestion(key: "body", name: "Body"),
        ServiceCategorySuggestion(key: "hairRemoval", name: "Hair removal")
    ]

    private func row(_ key: String, _ category: String) -> OnboardingServiceRow {
        let suggestion = SuggestedService(
            key: key, name: key, categoryKey: category, category: category, minutes: 60, followUpWeeks: nil,
            selected: false, photos: false
        )
        return OnboardingServiceRow(
            source: .suggestion(key), service: DraftService(suggestion), suggestion: suggestion, isChosen: false
        )
    }

    @Test("Rows go under their category, in the profession's order of categories and the country's order inside")
    func grouped() {
        let rows = [row("wax", "hairRemoval"), row("glow", "face"), row("lymph", "body"), row("peel", "face")]
        let blocks = OnboardingCategoryBlocks.blocks(rows, categories: categories)
        #expect(blocks.map(\.key) == ["face", "body", "hairRemoval"])
        #expect(blocks.map(\.title) == ["Face", "Body", "Hair removal"])
        #expect(blocks.map { $0.rows.map(\.id) } == [["glow", "peel"], ["lymph"], ["wax"]])
    }

    @Test("A category with no suggestion is not shown; one category alone has no heading")
    func emptyAndAlone() {
        let two = OnboardingCategoryBlocks.blocks(
            [row("glow", "face"), row("wax", "hairRemoval")], categories: categories
        )
        #expect(two.map(\.key) == ["face", "hairRemoval"])
        let one = OnboardingCategoryBlocks.blocks([row("glow", "face"), row("peel", "face")], categories: categories)
        #expect(one.map(\.key) == ["face"] && one.map(\.title) == [nil])
        #expect(OnboardingCategoryBlocks.blocks([], categories: categories).isEmpty)
    }

    @Test("A key the profession does not list still shows, after the listed ones")
    func unknownKeyLast() {
        let blocks = OnboardingCategoryBlocks.blocks([row("x", "other"), row("glow", "face")], categories: categories)
        #expect(blocks.map(\.key) == ["face", "other"])
        #expect(blocks.map(\.title) == ["Face", nil])
    }

    @Test("The Services step groups the shipped catalog: an esthetician in Brazil sees Face, Body and Hair removal")
    func shippedEsthetician() throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: .en),
            services: try ServiceCatalog.loadBundled(localization: .en)
        )
        var draft = makeDraft(professions: [.esthetician])
        draft.regionCode = "BR"
        let groups = catalog.list(for: draft).groups
        #expect(groups.map(\.title) == [nil])
        #expect(groups.first?.categories.map(\.title) == ["Face", "Body", "Hair removal"])
        let saved = OnboardingBuilder.build(draft: selectingAll(draft, catalog), catalog: catalog, now: .now)
        #expect(Set(saved.services.map(\.category)) == ["Face", "Body", "Hair removal"], "the services land in them")
    }

    @Test("Every profession of the shipped catalog groups its suggestions in every country without an empty block",
          arguments: AppLocalization.allCases)
    func shippedEveryProfession(localization: AppLocalization) throws {
        let catalog = SetupCatalog(
            professions: try ProfessionCatalog.loadBundled(localization: localization),
            services: try ServiceCatalog.loadBundled(localization: localization)
        )
        for region in catalog.services.markets.markets.keys {
            for profession in ProfessionID.allCases {
                var draft = makeDraft(professions: [profession])
                draft.regionCode = region
                let categories = catalog.list(for: draft).groups.flatMap(\.categories)
                #expect(!categories.isEmpty && categories.allSatisfy { !$0.rows.isEmpty }, "\(region) \(profession)")
                #expect(categories.count == 1 || categories.allSatisfy { $0.title?.isEmpty == false })
            }
        }
    }

    private func selectingAll(_ draft: OnboardingDraft, _ catalog: SetupCatalog) -> OnboardingDraft {
        var all = draft
        all.selectedServiceKeys = Set(catalog.list(for: draft).rows.compactMap(\.key))
        return all
    }
}
