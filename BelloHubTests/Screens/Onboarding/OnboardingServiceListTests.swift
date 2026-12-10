//
//  OnboardingServiceListTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnboardingServiceList")
struct OnboardingServiceListTests {
    private let catalog = makeSetupCatalog()

    private func draft(_ professions: [ProfessionID] = [.esthetician]) -> OnboardingDraft {
        var draft = makeDraft(professions: professions)
        draft.selectedServiceKeys = ["est.glow"]
        return draft
    }

    @Test("The sheet's categories: every row's, in the order on screen, each once, cleaned, then the sheet's own")
    func categories() throws {
        var draft = draft()
        draft.customServices = [
            DraftService(name: "Mine", category: "  Brows  "), DraftService(name: "Twin", category: "brows"),
            DraftService(name: "Loose", category: " ")
        ]
        let list = catalog.list(for: draft)
        let suggested = try #require(list.row(.suggestion("est.glow"))).service.category

        let categories = list.categories()
        #expect(categories.first == "Brows", "hers come first, as on screen")
        #expect(categories.filter { OnboardingRules.comparisonKey($0) == "brows" } == ["Brows"])
        #expect(categories.contains(suggested) && !categories.contains(""))
        #expect(Set(categories.map(OnboardingRules.comparisonKey)).count == categories.count)
        #expect(list.categories(including: "Lashes") == categories + ["Lashes"])
        #expect(list.categories(including: "BROWS") == categories, "one she has already, in another case")
    }

    @Test("One profession needs no heading; two have one each")
    func headings() {
        #expect(catalog.list(for: draft()).groups.map(\.title) == [nil])
        #expect(catalog.list(for: draft([.esthetician, .hair])).groups.map(\.title) == ["Esthetician", "Hair stylist"])
    }

    @Test("Hers come first: the ones she created, then edited suggestions her lists no longer have")
    func hersFirst() throws {
        var draft = draft()
        draft.customServices = [DraftService(name: "Mine")]
        draft.edits["hair.cut"] = SuggestionEdit(
            service: DraftService(name: "My cut"), keepsName: true, keepsCategory: true
        )
        draft.selectedServiceKeys.insert("hair.cut")
        let list = catalog.list(for: draft)
        #expect(list.groups.count == 2 && list.groups[0].profession == nil)
        #expect(list.groups[0].rows.map(\.service.name) == ["Mine", "My cut"])
        #expect(list.groups[0].rows.allSatisfy { $0.isHers && $0.isChosen })
        #expect(list.chosen.map(\.service.name) == ["Mine", "My cut", "Glow Facial"])
    }

    @Test("An edited suggestion stays in its place and keeps the suggestion it can go back to")
    func editedInPlace() throws {
        var draft = draft()
        let row = try #require(catalog.list(for: draft).row(.suggestion("est.glow")))
        var edited = row.service
        edited.minutes = 150
        draft.store(edited, for: row)
        let now = try #require(catalog.list(for: draft).groups.first?.rows.first)
        #expect(now.source == .suggestion("est.glow") && now.service.minutes == 150 && !now.isHers)
        #expect(now.suggestion?.minutes == 60)
    }

    @Test("A name she did not change follows the language; one she typed stays")
    func namesFollowTheLanguage() throws {
        var draft = draft()
        let row = try #require(catalog.list(for: draft).row(.suggestion("est.glow")))
        var edited = row.service
        edited.minutes = 90
        draft.store(edited, for: row)
        let portuguese = makeSetupCatalog(localization: .ptBR)
        #expect(portuguese.list(for: draft).row(.suggestion("est.glow"))?.service.name == "Limpeza de pele")
        edited.name = "Glow de verão"
        draft.store(edited, for: row)
        #expect(portuguese.list(for: draft).row(.suggestion("est.glow"))?.service.name == "Glow de verão")
    }

    @Test("A tap switches one of hers off without removing it; the sheet removes it, and it can come back in its place")
    func toggleAndRemove() throws {
        var draft = draft()
        let first = DraftService(name: "First")
        let second = DraftService(name: "Second")
        draft.customServices = [second, first]
        let row = try #require(catalog.list(for: draft).row(.own(second.id)))
        draft.toggle(row)
        #expect(draft.customServices.count == 2)
        let off = try #require(catalog.list(for: draft).row(.own(second.id)))
        #expect(!off.isChosen)

        let before = draft
        draft.remove(off)
        #expect(draft.customServices.map(\.name) == ["First"] && draft.switchedOffServices.isEmpty)
        draft.restore(off, from: before)
        #expect(draft == before)
    }

    @Test("A kept suggestion can be removed and restored too")
    func removeKept() throws {
        var draft = draft()
        draft.edits["hair.cut"] = SuggestionEdit(
            service: DraftService(name: "My cut"), keepsName: true, keepsCategory: true
        )
        draft.selectedServiceKeys.insert("hair.cut")
        let row = try #require(catalog.list(for: draft).row(.kept("hair.cut")))
        let before = draft
        draft.remove(row)
        #expect(catalog.list(for: draft).row(.kept("hair.cut")) == nil)
        draft.restore(row, from: before)
        #expect(draft == before)
    }

    @Test("Names for the sheet's check leave out the row being edited")
    func namesForTheCheck() {
        let list = catalog.list(for: draft())
        #expect(list.names(besides: .suggestion("est.glow")) == ["Chemical Peel", "Consultation"])
        #expect(list.names(besides: nil).count == 3)
    }
}
