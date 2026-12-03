//
//  OnboardingServiceChangesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("OnboardingServiceChanges")
struct OnboardingServiceChangesTests {
    private let catalog = makeSetupCatalog()
    private let regions = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    private func started(
        _ professions: [ProfessionID] = [.esthetician], in region: String = "BR"
    ) throws -> OnboardingDraft {
        var draft = makeDraft(professions: [])
        draft.changeRegion(to: try #require(regions.preset(for: region)), deviceTimeZoneID: "America/Sao_Paulo")
        for profession in professions {
            draft = OnboardingServiceChanges.toggling(profession, in: draft, catalog: catalog)
        }
        return draft
    }

    private func moved(_ draft: OnboardingDraft, to region: String) throws -> OnboardingDraft {
        OnboardingServiceChanges.changingRegion(
            in: draft, to: try #require(regions.preset(for: region)), deviceTimeZoneID: "America/Sao_Paulo",
            catalog: catalog
        )
    }

    private func edit(_ key: String, in draft: inout OnboardingDraft, _ change: (inout DraftService) -> Void) throws {
        let row = try #require(catalog.list(for: draft).row(.suggestion(key)))
        var service = row.service
        change(&service)
        draft.store(service, for: row)
    }

    // MARK: - Prices and the currency

    @Test("A price of hers lost to another currency is remembered, to be said; with the same currency nothing is")
    func clearedPrices() throws {
        var draft = try started(in: "PT")
        try edit("est.glow", in: &draft) { $0.priceAmount = 100 }
        #expect(try moved(draft, to: "ES").clearedPrices == nil, "both in euro")
        #expect(try moved(draft, to: "BR").clearedPrices == true)
        #expect(try moved(started(in: "PT"), to: "BR").clearedPrices == nil, "no price of hers to lose")
    }

    // MARK: - Professions

    @Test("A profession she adds brings its preselected services; what she chose before stays")
    func addProfession() throws {
        var draft = try started()
        draft.selectedServiceKeys.insert("est.peel")
        let changed = OnboardingServiceChanges.toggling(.hair, in: draft, catalog: catalog)
        #expect(changed.selectedServiceKeys == ["est.glow", "est.consult", "est.peel", "hair.cut"])
    }

    @Test("A profession turned off takes its untouched picks; a suggestion she edited and chose stays as hers")
    func dropProfession() throws {
        var draft = try started([.esthetician, .hair])
        try edit("est.glow", in: &draft) { $0.priceAmount = 100 }
        let changed = OnboardingServiceChanges.toggling(.esthetician, in: draft, catalog: catalog)
        #expect(changed.professions == [.hair])
        #expect(changed.selectedServiceKeys == ["est.glow", "hair.cut"])
        let kept = try #require(catalog.list(for: changed).row(.kept("est.glow")))
        #expect(kept.isHers && kept.isChosen && kept.service.priceAmount == 100)

        let back = OnboardingServiceChanges.toggling(.esthetician, in: changed, catalog: catalog)
        #expect(catalog.list(for: back).row(.suggestion("est.glow"))?.service.priceAmount == 100, "back in its place")
    }

    @Test("An edited suggestion she had switched off goes with its profession")
    func dropProfessionWithUnchosenEdit() throws {
        var draft = try started([.esthetician, .hair])
        try edit("est.glow", in: &draft) { $0.minutes = 120 }
        draft.selectedServiceKeys.remove("est.glow")
        let changed = OnboardingServiceChanges.toggling(.esthetician, in: draft, catalog: catalog)
        #expect(changed.edits.isEmpty && !catalog.list(for: changed).rows.contains { $0.isHers })
    }

    // MARK: - Country

    @Test("Suggestions nobody touched become the new country's, with its minutes")
    func untouched() throws {
        let changed = try moved(started(), to: "US")
        #expect(changed.selectedServiceKeys == ["est.glow", "est.mask"])
        #expect(catalog.list(for: changed).row(.suggestion("est.glow"))?.service.minutes == 75)
        #expect(changed.currencyCode == "USD" && changed.droppedServiceNames == nil)
    }

    @Test("Picks she made stay while the country suggests them; the rest are named")
    func touched() throws {
        var draft = try started()
        draft.selectedServiceKeys = ["est.peel", "est.consult"]
        let changed = try moved(draft, to: "US")
        #expect(changed.selectedServiceKeys == ["est.peel"])
        #expect(changed.droppedServiceNames == ["Consultation"])
    }

    @Test("When none of her picks exists in the country, its preselected services take their place")
    func nothingLeft() throws {
        var draft = try started()
        draft.selectedServiceKeys = ["est.consult"]
        let changed = try moved(draft, to: "US")
        #expect(changed.selectedServiceKeys == ["est.glow", "est.mask"])
        #expect(changed.droppedServiceNames == ["Consultation"])
    }

    @Test("There and back loses nothing: a pick only the first country has is chosen again, and the line goes")
    func thereAndBack() throws {
        var draft = try started()
        draft.selectedServiceKeys = ["est.peel", "est.consult"]
        let back = try moved(moved(draft, to: "US"), to: "BR")
        #expect(back.selectedServiceKeys == ["est.peel", "est.consult"] && back.droppedPicks == nil)

        draft.selectedServiceKeys = ["est.consult"]
        let replaced = try moved(moved(draft, to: "US"), to: "BR")
        #expect(replaced.selectedServiceKeys.contains("est.consult") && replaced.droppedPicks == nil)
    }

    @Test("Through two countries the line names every pick the second one does not have")
    func droppedTwice() throws {
        var draft = try started()
        draft.selectedServiceKeys = ["est.peel", "est.consult", "est.glow"]
        let changed = try moved(moved(draft, to: "US"), to: "ES")
        #expect(changed.selectedServiceKeys == ["est.glow"])
        #expect(changed.droppedServiceNames == ["Consultation", "Acid Peel"])
    }

    @Test("A pick that comes back is not chosen beside a service of hers with its name")
    func backBesideHers() throws {
        var draft = try started()
        draft.selectedServiceKeys = ["est.peel", "est.consult"]
        var abroad = try moved(draft, to: "US")
        abroad.customServices = [DraftService(name: "consultation")]
        let back = try moved(abroad, to: "BR")
        #expect(back.selectedServiceKeys == ["est.peel"] && back.droppedPicks == nil)
    }

    @Test("The line forgets the picks of a profession she turns off")
    func droppedGoWithTheProfession() throws {
        var draft = try started([.esthetician, .hair])
        draft.selectedServiceKeys = ["est.peel", "est.consult", "hair.cut"]
        let changed = try moved(draft, to: "US")
        #expect(changed.droppedServiceNames == ["Consultation"])
        let without = OnboardingServiceChanges.toggling(.esthetician, in: changed, catalog: catalog)
        #expect(without.droppedPicks == nil)
        let hairOff = OnboardingServiceChanges.toggling(.hair, in: changed, catalog: catalog)
        #expect(hairOff.droppedServiceNames == ["Consultation"], "another profession's stay")
    }

    @Test("A service that became hers and is switched off stays, switched off")
    func keptAndOff() throws {
        var draft = try started()
        try edit("est.consult", in: &draft) { $0.minutes = 50 }
        var abroad = try moved(draft, to: "US")
        abroad.toggle(try #require(catalog.list(for: abroad).row(.kept("est.consult"))))
        let further = try moved(abroad, to: "ES")
        let row = try #require(catalog.list(for: further).row(.kept("est.consult")))
        #expect(!row.isChosen && row.service.minutes == 50)
    }

    @Test("A profession whose preselected service she already had as her own still counts as untouched")
    func untouchedBesideHers() throws {
        var draft = try started([])
        draft.customServices = [DraftService(name: "Glow facial")]
        draft = OnboardingServiceChanges.toggling(.esthetician, in: draft, catalog: catalog)
        #expect(draft.selectedServiceKeys == ["est.consult"])
        let changed = try moved(draft, to: "US")
        #expect(changed.selectedServiceKeys == ["est.mask"] && changed.droppedPicks == nil)
    }

    @Test("A profession she emptied on purpose stays empty")
    func emptiedOnPurpose() throws {
        var draft = try started([.esthetician, .hair])
        draft.selectedServiceKeys = ["hair.cut"]
        #expect(try moved(draft, to: "US").selectedServiceKeys == ["hair.cut"])
    }

    @Test("Another currency takes her prices away; names, times and the rest stay, hers and edited")
    func currencyClearsPrices() throws {
        var draft = try started()
        draft.customServices = [DraftService(name: "Mine", priceAmount: 120, minutes: 90)]
        try edit("est.glow", in: &draft) { $0.minutes = 105; $0.priceAmount = 150 }
        try edit("est.consult", in: &draft) { $0.name = "Skin talk"; $0.priceAmount = 50 }
        let changed = try moved(draft, to: "US")

        let list = catalog.list(for: changed)
        #expect(list.row(.own(draft.customServices[0].id))?.service.priceAmount == nil)
        #expect(list.row(.own(draft.customServices[0].id))?.service.minutes == 90)
        let glow = try #require(list.row(.suggestion("est.glow")))
        #expect(glow.service.minutes == 105 && glow.service.priceAmount == nil && glow.isChosen)
        let talk = try #require(list.row(.kept("est.consult")))
        #expect(talk.service.name == "Skin talk" && talk.service.priceAmount == nil && talk.isChosen)
    }

    @Test("The same currency keeps her prices")
    func sameCurrencyKeepsPrices() throws {
        var draft = try started(in: "PT")
        draft.customServices = [DraftService(name: "Mine", priceAmount: 120)]
        try edit("est.glow", in: &draft) { $0.priceAmount = 70 }
        let changed = try moved(draft, to: "ES")
        #expect(changed.currencyCode == "EUR")
        #expect(changed.customServices[0].priceAmount == 120)
        #expect(catalog.list(for: changed).row(.suggestion("est.glow"))?.service.priceAmount == 70)
    }

    @Test("An edit that only had a price is the suggestion again once the price goes")
    func editThatWasOnlyAPrice() throws {
        var draft = try started(in: "PT")
        try edit("est.glow", in: &draft) { $0.priceAmount = 70 }
        let changed = try moved(draft, to: "BR")
        #expect(changed.edits.isEmpty && changed.selectedServiceKeys.contains("est.glow"))
    }

    @Test("Her rows keep the words she has seen, even where the country says it another way")
    func pinnedNames() throws {
        var draft = try started()
        draft.selectedServiceKeys.insert("est.peel")
        try edit("est.peel", in: &draft) { $0.minutes = 55 }
        let changed = try moved(draft, to: "US")
        #expect(catalog.list(for: changed).row(.suggestion("est.peel"))?.service.name == "Chemical Peel")
    }

    @Test("A country change with no profession yet changes no service")
    func noProfession() throws {
        let changed = try moved(started([]), to: "US")
        #expect(changed.selectedServiceKeys.isEmpty && changed.droppedServiceNames == nil)
    }
}
