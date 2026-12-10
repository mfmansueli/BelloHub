//
//  OnboardingViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("OnboardingViewModel")
struct OnboardingViewModelTests {
    @MainActor
    final class FinishCounter {
        var calls = 0
    }

    private struct Rig {
        let model: OnboardingViewModel
        let vault: VaultService
        let profile: ProfileService
        let finished: FinishCounter
    }

    private func makeRig(vaultAvailable: Bool = true, professions: [ProfessionID] = []) -> Rig {
        let vault = VaultService(repository: vaultAvailable ? InMemoryClientRecordRepository() : nil)
        let profile = ProfileService(vault: vault)
        let finished = FinishCounter()
        let draft = makeDraft(professions: [], name: "")
        let model = OnboardingViewModel(
            draft: draft, catalog: makeSetupCatalog(), profile: profile, now: { TestClock.now },
            makeID: { UUID() }, onFinished: { finished.calls += 1 }
        )
        // Through the ViewModel, so the catalog's preselected services and tags are applied as in the app.
        professions.forEach { model.toggle($0) }
        return Rig(model: model, vault: vault, profile: profile, finished: finished)
    }

    @Test("The region she picked in the first step is what gets saved")
    func regionIsSaved() async throws {
        let rig = makeRig(professions: [.hair])
        let regions = try RegionCatalog.loadBundled()
        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(), profile: rig.profile,
            regions: regions, deviceTimeZoneID: "America/Sao_Paulo", onFinished: {}
        )
        #expect(model.region?.code == "BR")
        model.setRegion(try #require(regions.preset(for: "PT")))
        model.toggle(.hair)

        await model.finishAsync()

        let stored = try #require(try await rig.vault.repository?.profile())
        #expect(stored.regionCode == "PT" && stored.currencyCode == "EUR" && stored.timeZoneID == "Europe/Lisbon")
    }

    @Test("Choosing for real the country a Dutch iPhone borrowed takes that country's currency and time zone")
    func borrowedCountryChosen() throws {
        let regions = try RegionCatalog.loadBundled()
        let model = OnboardingViewModel(
            draft: OnboardingDraft.initial(
                regions: regions, deviceRegion: "NL", languageCode: "nl", preferredLanguages: ["en"],
                deviceTimeZoneID: "Europe/Amsterdam"
            ),
            catalog: makeSetupCatalog(), profile: ProfileService(vault: VaultService(repository: nil)),
            regions: regions, deviceTimeZoneID: "Europe/Amsterdam", onFinished: {}
        )
        #expect(model.draft.regionCode == "GB" && model.draft.currencyCode == "EUR")
        model.setRegion(try #require(regions.preset(for: "GB")))
        #expect(model.draft.currencyCode == "GBP" && model.draft.timeZoneID == "Europe/London")
    }

    @Test("Continue stays off until the step is valid, and the steps move forward and back")
    func navigation() {
        let rig = makeRig()
        let model = rig.model
        #expect(model.step == .about && !model.canContinue)
        model.goNext()
        #expect(model.step == .about)

        model.setDisplayName("Maria")
        model.goNext()
        #expect(model.step == .workplace && model.isMovingForward)
        model.goNext()
        #expect(model.step == .profession, "everything on Where do you see clients is optional")
        model.goNext()
        #expect(model.step == .profession)

        model.toggle(.esthetician)
        model.goNext()
        #expect(model.step == .services)

        model.goBack()
        #expect(model.step == .profession && !model.isMovingForward)
    }

    @Test("Choosing a profession picks its preselected services and tags; dropping it removes them")
    func professionChoice() throws {
        let model = makeRig().model
        model.toggle(.esthetician)
        #expect(model.draft.selectedServiceKeys == ["est.glow", "est.consult"])
        #expect(model.draft.selectedTagKeys.contains("est.sensitive"))
        #expect(!model.draft.selectedTagKeys.contains("est.vip"))

        model.toggleService(try #require(model.serviceList.row(.suggestion("est.peel"))))
        model.toggle(.hair)
        #expect(model.draft.selectedServiceKeys == ["est.glow", "est.consult", "est.peel", "hair.cut"])
        #expect(model.serviceList.rows.count == 5)

        model.toggle(.esthetician)
        #expect(model.draft.selectedServiceKeys == ["hair.cut"])
        #expect(model.draft.professions == [.hair])
    }

    @Test("A suggestion is edited and goes back to itself when the values are the suggestion's again")
    func editSuggestion() throws {
        let model = makeRig(professions: [.esthetician]).model
        let row = try #require(model.serviceList.row(.suggestion("est.glow")))
        var edited = row.service
        edited.minutes = 75
        edited.priceAmount = 120
        #expect(model.saveService(edited, for: row))

        let changed = try #require(model.serviceList.row(.suggestion("est.glow")))
        #expect(changed.service.minutes == 75 && changed.service.priceAmount == 120 && changed.isChosen)
        #expect(changed.service.name == "Glow Facial" && changed.suggestion?.minutes == 60)

        #expect(model.saveService(row.service, for: changed))
        #expect(model.draft.edits.isEmpty)
    }

    @Test("A service cannot take the name of another one on the list, its own name is fine")
    func takenNames() throws {
        let model = makeRig(professions: [.esthetician]).model
        let row = try #require(model.serviceList.row(.suggestion("est.glow")))
        var edited = row.service
        edited.name = "consultation"
        #expect(model.issues(in: edited, editing: row) == [.nameTaken])
        #expect(!model.saveService(edited, for: row))
        edited.name = "glow facial"
        #expect(model.issues(in: edited, editing: row).isEmpty)
        #expect(!model.addCustomService(DraftService(name: "Glow facial")))
    }

    @Test("Continue on the services step needs one chosen service, whatever kind")
    func needsOneService() throws {
        let model = makeRig(professions: [.esthetician]).model
        model.setDisplayName("Maria")
        for _ in 0..<3 { model.goNext() }
        #expect(model.step == .services && model.canContinue)
        for row in model.serviceList.chosen { model.toggleService(row) }
        #expect(!model.canContinue && model.readyServices.active == 0)
        model.goNext()
        #expect(model.step == .services)

        #expect(model.addCustomService(DraftService(name: "Mine")))
        #expect(model.canContinue && model.readyServices.active == 1)
    }

    @Test("Custom services are added only when valid, and can be removed")
    func customServices() {
        let model = makeRig(professions: [.esthetician]).model
        #expect(!model.addCustomService(DraftService(name: " ")))
        let service = DraftService(name: "Brazilian Glow", priceAmount: 120, minutes: 90)
        #expect(model.addCustomService(service))
        #expect(model.draft.customServices.map(\.name) == ["Brazilian Glow"])
        let second = DraftService(name: "Lash Bath")
        #expect(model.addCustomService(second))
        let top = model.serviceList.rows.prefix(2).map(\.service.name)
        #expect(top == ["Lash Bath", "Brazilian Glow"], "newest on top")
        if let row = model.serviceList.row(.own(service.id)) { model.removeService(row) }
        #expect(model.draft.customServices.map(\.id) == [second.id])
    }

    @Test("Progress is saved after every change; a new ViewModel resumes on the same step with the same choices")
    func progressResumes() async throws {
        let suite = "onboarding-progress-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = OnboardingProgressStore(defaults: defaults, userID: "user-1")
        let profile = ProfileService(vault: VaultService(repository: InMemoryClientRecordRepository()))
        let first = OnboardingViewModel(
            draft: makeDraft(professions: [], name: ""), catalog: makeSetupCatalog(), profile: profile, progress: store,
            onFinished: {}
        )
        first.setDisplayName("Maria")
        first.goNext()
        first.setWorkplaceMode(.clientHomes)
        first.goNext()
        first.toggle(.hair)
        first.goNext()

        let resumed = OnboardingViewModel(
            draft: makeDraft(professions: [], name: ""), catalog: makeSetupCatalog(), profile: profile, progress: store,
            onFinished: {}
        )
        #expect(resumed.step == .services)
        #expect(resumed.draft.displayName == "Maria" && resumed.draft.professions == [.hair])
        #expect(resumed.workplaceMode == .clientHomes)
        #expect(resumed.draft.selectedServiceKeys == ["hair.cut"])

        await resumed.finishAsync()
        #expect(store.load() == nil)
        let other = OnboardingProgressStore(defaults: defaults, userID: "user-2")
        #expect(other.load() == nil)
    }

    @Test("Finishing saves the whole workspace together and tells the app once")
    func finish() async throws {
        let rig = makeRig(professions: [.esthetician])
        rig.model.setDisplayName("Maria Silva")

        await rig.model.finishAsync()

        #expect(rig.finished.calls == 1)
        #expect(rig.model.errorMessage == nil)
        let repository = try #require(rig.vault.repository)
        let stored = try #require(try await repository.profile())
        // The setup no longer asks for the word for clients or the tags: the defaults are stored.
        #expect(stored.displayName == "Maria Silva" && stored.clientTerm == .client)
        #expect(try await repository.services().map(\.name) == ["Glow Facial", "Consultation"])
        #expect(try await repository.tags().map(\.name) == ["Sensitive Skin"])
        #expect(try await repository.recordTemplate()?.enabledKeys(for: .esthetician) == ["est.skin"])
        #expect(rig.profile.profile?.displayName == "Maria Silva")
        #expect(rig.profile.clientTerm == .client)
    }

    @Test("When the vault cannot be opened nothing is reported as finished and she can try again")
    func finishFails() async {
        let rig = makeRig(vaultAvailable: false, professions: [.esthetician])
        rig.model.setDisplayName("Maria Silva")

        await rig.model.finishAsync()

        #expect(rig.finished.calls == 0)
        #expect(rig.model.errorMessage != nil)
        #expect(!rig.model.isSaving)
        #expect(rig.profile.profile == nil)
    }

    @Test("A second tap while saving does nothing")
    func finishOnce() async {
        let rig = makeRig(professions: [.hair])
        rig.model.setDisplayName("Maria")
        async let first: Void = rig.model.finishAsync()
        async let second: Void = rig.model.finishAsync()
        _ = await (first, second)
        #expect(rig.finished.calls == 1)
    }
}

@Suite("OnboardingDraft")
struct OnboardingDraftTests {
    private let regions = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    private func initial(region: String?, language: String?, preferred: [String], zone: String) -> OnboardingDraft {
        OnboardingDraft.initial(
            regions: regions, deviceRegion: region, languageCode: language, preferredLanguages: preferred,
            deviceTimeZoneID: zone
        )
    }

    @Test("A phone in Brazil starts as Brazil, in Portuguese, in the phone's time zone")
    func brazil() {
        let draft = initial(region: "BR", language: "pt", preferred: ["pt-BR"], zone: "America/Manaus")
        #expect(draft.regionCode == "BR" && draft.currencyCode == "BRL")
        #expect(draft.localization == .ptBR)
        #expect(draft.timeZoneID == "America/Manaus")
        #expect(draft.bookingLocaleIDs == ["pt-BR", "en"])
    }

    @Test("A time zone outside the region falls back to the region's first one")
    func timeZoneFallback() {
        let draft = initial(region: "PT", language: "pt", preferred: ["pt-PT"], zone: "Asia/Tokyo")
        #expect(draft.regionCode == "PT" && draft.timeZoneID == "Europe/Lisbon" && draft.localization == .ptPT)
    }

    @Test("A region without a preset still gets a usable start")
    func unknownRegion() {
        let draft = initial(region: "NL", language: "nl", preferred: ["nl-NL"], zone: "Europe/Amsterdam")
        #expect(!draft.regionCode.isEmpty && !draft.currencyCode.isEmpty)
        #expect(draft.localization == .enGB)
    }

    @Test("A region without a preset reads English and keeps its own currency and time zone (docs/16: NL, EUR)")
    func unknownRegionKeepsItsCurrency() {
        // What the setup passes on a Dutch iPhone: the device language, and the interface (English) as preferred.
        let draft = initial(region: "NL", language: "nl", preferred: ["en"], zone: "Europe/Amsterdam")
        #expect(draft.regionCode == "GB")
        #expect(draft.localization == .en)
        #expect(draft.currencyCode == "EUR")
        #expect(draft.timeZoneID == "Europe/Amsterdam")
    }

    @Test("A region with its own preset keeps the preset's currency")
    func knownRegionKeepsPresetCurrency() {
        let draft = initial(region: "IE", language: "en", preferred: ["en-IE"], zone: "Europe/Dublin")
        #expect(draft.regionCode == "IE" && draft.currencyCode == "EUR" && draft.localization == .enGB)
    }

    @Test("Moving the business to another region changes currency, time zone and booking languages only")
    func changeRegion() throws {
        var draft = initial(region: "BR", language: "pt", preferred: ["pt-BR"], zone: "America/Sao_Paulo")
        let portugal = try #require(regions.preset(for: "PT"))

        draft.changeRegion(to: portugal, deviceTimeZoneID: "America/Sao_Paulo")

        #expect(draft.regionCode == "PT" && draft.currencyCode == "EUR")
        #expect(draft.timeZoneID == "Europe/Lisbon")
        #expect(draft.bookingLocaleIDs == portugal.localizations)
        #expect(draft.localization == .ptBR)

        // A phone whose time zone the new region also uses keeps it.
        let spain = try #require(regions.preset(for: "ES"))
        draft.changeRegion(to: spain, deviceTimeZoneID: "Atlantic/Canary")
        #expect(draft.timeZoneID == "Atlantic/Canary")
    }

    @Test("A Spanish phone in the United States speaks the Mexican voice")
    func spanishInTheUnitedStates() {
        let draft = initial(region: "US", language: "es", preferred: ["es-US"], zone: "America/New_York")
        #expect(draft.regionCode == "US" && draft.localization == .esMX)
    }
}
