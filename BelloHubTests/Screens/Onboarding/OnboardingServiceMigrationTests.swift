//
//  OnboardingServiceMigrationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Setups started before the list of services. The text is what that version wrote, field by field.
@Suite("OnboardingServiceMigration")
struct OnboardingServiceMigrationTests {
    private let catalog = makeSetupCatalog()

    private func progress(
        step: String, selected: [String], first: String, minutes: String = "{}", prices: String = "{}",
        custom: String = "[]", region: String = "BR"
    ) throws -> OnboardingProgress {
        let json = """
        {"stepName": "\(step)", "draft": {"displayName": "Maria", "businessName": "", "regionCode": "\(region)",
         "timeZoneID": "America/Sao_Paulo", "currencyCode": "BRL", "localization": "pt-BR",
         "bookingLocaleIDs": ["pt-BR", "en"], "professions": ["esthetician"],
         "selectedServiceKeys": \(selected), "firstServiceKey": "\(first)", "serviceMinutes": \(minutes),
         "servicePrices": \(prices), "customServices": \(custom), "clientTerm": "client", "vocabulary": [],
         "selectedTagKeys": ["est.sensitive"], "customTags": [], "fieldOverrides": {}, "intakeOverrides": {}}}
        """
        return try JSONDecoder().decode(OnboardingProgress.self, from: Data(json.utf8))
    }

    private func migrated(_ progress: OnboardingProgress) -> OnboardingDraft {
        OnboardingServiceMigration.migrated(progress.draft, step: progress.step, catalog: catalog)
    }

    @Test("Her duration and price become edits of the suggestion, which is still saved first")
    func overrides() throws {
        let draft = migrated(try progress(
            step: "ready", selected: ["est.consult", "est.glow"], first: "est.consult",
            minutes: #"{"est.consult": 45}"#, prices: #"{"est.consult": 80.5}"#
        ))
        let chosen = catalog.list(for: draft).chosen
        #expect(chosen.map(\.service.name) == ["Consultation", "Glow Facial"])
        #expect(chosen[0].service.minutes == 45 && chosen[0].service.priceAmount == Decimal(string: "80.5"))
        #expect(chosen[1].service.minutes == 60)
        #expect(draft.serviceMinutes.isEmpty && draft.servicePrices.isEmpty)
    }

    @Test("An alias is today's key, and a retired service she had chosen stays as hers")
    func aliasAndRetired() throws {
        let draft = migrated(try progress(step: "services", selected: ["est.old", "est.gone"], first: "est.gone"))
        #expect(draft.selectedServiceKeys == ["est.glow", "est.gone"])
        let kept = try #require(catalog.list(for: draft).row(.kept("est.gone")))
        #expect(kept.service.name == "Old Facial" && kept.service.minutes == 50)
        #expect(kept.service.followUpWeeks == 5 && kept.service.remindsPhotos)
        #expect(catalog.list(for: draft).chosen.first?.key == "est.gone", "her first service is still first")
    }

    @Test("The time beside a service she had chosen stays, even where her country suggests another")
    func timeSheSaw() throws {
        let draft = migrated(try progress(
            step: "ready", selected: ["est.glow"], first: "est.glow", prices: #"{"est.peel": 70}"#, region: "US"
        ))
        let glow = try #require(catalog.list(for: draft).row(.suggestion("est.glow")))
        #expect(glow.service.minutes == 60 && glow.suggestion?.minutes == 75, "and Restore offers the country's")
        let peel = try #require(catalog.list(for: draft).row(.suggestion("est.peel")))
        #expect(!peel.isChosen && peel.service.priceAmount == 70 && peel.service.name == "Acid Peel")
    }

    @Test("An alias keeps its own time; where today's service is not offered, its own words too")
    func aliasTimes() throws {
        let offered = migrated(try progress(step: "services", selected: ["est.talk"], first: "est.talk"))
        #expect(offered.firstServiceKey == "est.consult" && offered.selectedServiceKeys == ["est.consult"])
        #expect(catalog.list(for: offered).row(.suggestion("est.consult"))?.service.minutes == 20)

        let elsewhere = migrated(try progress(
            step: "services", selected: ["est.talk", "est.glow"], first: "est.talk", region: "US"
        ))
        let row = try #require(catalog.list(for: elsewhere).chosen.first)
        #expect(row.source == .kept("est.talk") && row.service.name == "First Talk" && row.service.minutes == 20)
    }

    @Test("Chosen together, an alias and today's service stay two services")
    func aliasBesideTodays() throws {
        let draft = migrated(try progress(
            step: "services", selected: ["est.consult", "est.talk"], first: "est.consult",
            prices: #"{"est.consult": 50, "est.talk": 10}"#
        ))
        let list = catalog.list(for: draft)
        #expect(list.chosen.count == 2)
        #expect(list.row(.suggestion("est.consult"))?.service.priceAmount == 50)
        #expect(list.row(.kept("est.talk"))?.service.priceAmount == 10)
    }

    @Test("Extras she had chosen stay when she had gone back to an earlier step")
    func wentBack() throws {
        let draft = migrated(try progress(step: "workplace", selected: ["est.glow", "est.peel"], first: "est.glow"))
        #expect(draft.selectedServiceKeys == ["est.glow", "est.peel"] && draft.firstServiceKey == "est.glow")
    }

    @Test("Services she typed stay, with their ids")
    func customServices() throws {
        let id = UUID()
        let custom = """
        [{"id": "\(id.uuidString)", "name": "Mine", "category": "Brows", "priceAmount": 90, "minutes": 40,
          "followUpWeeks": 4, "remindsPhotos": true, "sharesAftercare": true}]
        """
        let draft = migrated(try progress(
            step: "services", selected: ["est.glow"], first: "est.glow", custom: custom
        ))
        #expect(draft.customServices.map(\.id) == [id] && draft.customServices[0].priceAmount == 90)
        #expect(catalog.list(for: draft).chosen.map(\.service.name) == ["Glow Facial", "Mine"])
    }

    @Test("Before the services step, the picks she never saw become today's preselected ones")
    func beforeServices() throws {
        let draft = migrated(try progress(step: "profession", selected: ["est.glow"], first: "est.glow"))
        #expect(draft.selectedServiceKeys == ["est.glow", "est.consult"])
        #expect(draft.firstServiceKey == nil && draft.edits.isEmpty)
    }

    @Test("A key the catalog never had is left out, and an empty result gets today's preselected services")
    func unknownKey() throws {
        let draft = migrated(try progress(step: "services", selected: ["est.invented"], first: "est.invented"))
        #expect(draft.selectedServiceKeys == ["est.glow", "est.consult"])
    }

    @Test("A setup of today is not migrated again")
    func todaysDraft() {
        var draft = makeDraft(professions: [.esthetician])
        draft.selectedServiceKeys = ["est.glow"]
        draft.serviceMinutes = ["est.glow": 5]
        #expect(OnboardingServiceMigration.migrated(draft, step: .services, catalog: catalog) == draft)
    }

    @Test("The unfinished setup, with every service in it, goes when the account is deleted")
    func deletedWithTheAccount() {
        #expect(DefaultsKey.prefixesClearedOnAccountDeletion.contains(DefaultsKey.onboardingProgress))
    }

    @Test("A setup of today reads back as it was written")
    func roundTrip() throws {
        var draft = makeDraft(professions: [.esthetician])
        draft.edits["est.glow"] = SuggestionEdit(
            service: DraftService(name: "Glow", priceAmount: 10), keepsName: true, keepsCategory: false
        )
        draft.switchedOffServices = [UUID()]
        draft.servicesRegionCode = "BR"
        draft.droppedPicks = [DroppedPick(key: "est.consult", name: "Consultation")]
        let data = try JSONEncoder().encode(OnboardingProgress(stepName: "services", draft: draft))
        #expect(try JSONDecoder().decode(OnboardingProgress.self, from: data).draft == draft)
    }

    @MainActor
    @Test("The view model reads an old setup through the migration")
    func viewModel() throws {
        let suite = "onboarding-migration-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = OnboardingProgressStore(defaults: defaults, userID: "user-1")
        let old = try progress(step: "services", selected: ["est.gone"], first: "est.gone")
        store.save(old)
        let model = OnboardingViewModel(
            draft: makeDraft(professions: []), catalog: catalog,
            profile: ProfileService(vault: VaultService(repository: nil)), progress: store, onFinished: {}
        )
        #expect(model.step == .services && model.canContinue)
        #expect(model.serviceList.chosen.map(\.service.name) == ["Old Facial"])
    }
}
