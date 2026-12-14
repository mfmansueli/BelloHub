//
//  OnboardingWhatsAppTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "WhatsApp for clients" in the setup (D62-1): optional, checked like the Booking page screen, stored in her booking
/// setup when the workspace is saved.
@MainActor
@Suite("Onboarding WhatsApp for clients")
struct OnboardingWhatsAppTests {
    private struct Rig {
        let model: OnboardingViewModel
        let bookingSetup: BookingSetupService
    }

    private func makeRig(signInPhone: String? = nil) throws -> Rig {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let bookingSetup = BookingSetupService(vault: vault)
        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: vault),
            regions: try RegionCatalog.loadBundled(), bookingSetup: bookingSetup, signInPhone: signInPhone,
            deviceTimeZoneID: "America/Sao_Paulo", now: { TestClock.now }, onFinished: {}
        )
        model.toggle(.hair)
        return Rig(model: model, bookingSetup: bookingSetup)
    }

    @Test("The setup choice: untouched leaves it open, cleared is none, her sign-in phone is not stored twice")
    func setupChoice() {
        #expect(ClientWhatsApp.setupChoice(typed: nil, normalized: nil, signInPhone: "+5511987654321") == nil)
        #expect(ClientWhatsApp.setupChoice(typed: " ", normalized: nil, signInPhone: "+5511987654321") == "")
        #expect(ClientWhatsApp.setupChoice(typed: "", normalized: nil, signInPhone: nil) == nil, "Apple: none to hide")
        #expect(ClientWhatsApp.setupChoice(
            typed: "11 98765-4321", normalized: "+5511987654321", signInPhone: "+5511987654321"
        ) == nil)
        #expect(ClientWhatsApp.setupChoice(typed: "11 97777-1234", normalized: "+5511977771234", signInPhone: nil)
            == "+5511977771234")
    }

    @Test("Ready's checklist marks the WhatsApp number done only when the page will show one (ENTRY-01, D115)")
    func readyWhatsApp() throws {
        #expect(try makeRig(signInPhone: "+5511987654321").model.readyReadiness.state(of: .whatsApp) == .done)
        let apple = try makeRig()
        #expect(apple.model.readyReadiness.state(of: .whatsApp) == .open)
        apple.model.setClientWhatsApp(.typed("+5511977771234"))
        #expect(apple.model.readyReadiness.state(of: .whatsApp) == .done)
    }

    @Test("The live line's number: her sign-in phone untouched, nothing while she types, her number once whole (MR-O4)")
    func numberOnPage() throws {
        let phone = try makeRig(signInPhone: "+5511987654321").model
        #expect(phone.clientWhatsAppOnPage == PhoneFormatter.shown("+5511987654321"))
        let apple = try makeRig().model
        #expect(apple.clientWhatsAppOnPage == nil)
        apple.setClientWhatsApp(.typed("+55119777"))
        #expect(apple.clientWhatsAppOnPage == nil, "half a number is not on her page")
        apple.setClientWhatsApp(.typed("+5511977771234"))
        #expect(apple.clientWhatsAppOnPage == PhoneFormatter.shown("+5511977771234"))
        phone.setClientWhatsApp(.typed(" "))
        #expect(phone.clientWhatsAppOnPage == nil, "cleared: her page shows no button")
    }

    @Test("The field starts in her sign-in phone's country with the national number, else in her business country")
    func countryCode() throws {
        let portuguese = try makeRig(signInPhone: "+351912345678").model.clientWhatsApp
        #expect(portuguese.country == "PT" && !portuguese.text.contains("+"))
        let dutch = try makeRig(signInPhone: "+31612345678").model.clientWhatsApp
        #expect(dutch.country == "NL" && !dutch.text.contains("+"), "every country is in the list")
        let apple = try makeRig().model
        #expect(apple.clientWhatsApp.country == apple.draft.regionCode)
        apple.setClientWhatsApp(apple.phoneEditor.choosing("PT", in: apple.clientWhatsApp))
        apple.setClientWhatsApp(.typed("912 345 678", in: "PT"))
        #expect(apple.clientWhatsAppChoice == "+351912345678")
    }

    @Test("Changing the business country never rewrites or drops a typed number (P3.14)")
    func countryIsTheNumbersOwn() throws {
        let model = try makeRig().model
        model.setClientWhatsApp(.typed("912 345 678", in: "PT"))
        model.setRegion(try #require(model.regions.preset(for: "ES")))
        #expect(model.clientWhatsApp.country == "PT" && model.clientWhatsAppChoice == "+351912345678")
    }

    @Test("A cleared field is back in the business country, whatever was in it")
    func clearedField() throws {
        let model = try makeRig().model
        let shared = PhoneFieldValue.typed("+1", in: "BR")
        #expect(shared.country == nil)
        model.setClientWhatsApp(shared)
        let change = PhoneFieldChange(action: .cut, start: 0, end: shared.text.utf16.count, replacement: "")
        model.setClientWhatsApp(model.phoneEditor.edited(model.clientWhatsApp, by: change).value)
        #expect(model.clientWhatsApp.isEmpty && model.clientWhatsApp.country == model.draft.regionCode)
    }

    @Test("A setup saved before the number had a country reads it in the business country saved with it, once")
    func oldProgress() throws {
        let suite = "onboarding-whatsapp-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = OnboardingProgressStore(defaults: defaults, userID: "user-1")
        var draft = makeDraft(professions: [.hair], name: "Maria")
        draft.clientWhatsApp = "11 97777-1234"
        store.save(OnboardingProgress(stepName: OnboardingStep.workplace.name, draft: draft))

        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: ""), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: VaultService(repository: InMemoryClientRecordRepository())),
            regions: try RegionCatalog.loadBundled(), progress: store, now: { TestClock.now }, onFinished: {}
        )
        #expect(model.clientWhatsApp.country == draft.regionCode && model.clientWhatsAppChoice == "+5511977771234")
        model.setRegion(try #require(model.regions.preset(for: "PT")))
        #expect(model.clientWhatsAppChoice == "+5511977771234")
    }

    @Test("A kept number that does not pass any more sends her back to see why; nothing is lost or saved without it")
    func badNumberAtTheEnd() async throws {
        let rig = try makeRig()
        rig.model.goNext()
        rig.model.setClientWhatsApp(.typed("123"))
        await rig.model.finishAsync()
        #expect(rig.model.step == .about && rig.model.clientWhatsAppFailure == .incomplete && rig.model.result == nil)
        #expect(rig.model.clientWhatsApp.text.filter(\.isNumber) == "123")
    }

    @Test("With a phone sign-in the field starts with her number; with Apple it starts empty")
    func prefill() throws {
        #expect(try makeRig(signInPhone: "+5511987654321").model.clientWhatsApp.text.contains("98765"))
        #expect(try makeRig().model.clientWhatsApp.isEmpty)
    }

    @Test("A number that cannot be right keeps her on About you with the reason; typing clears it")
    func wrongNumberStops() throws {
        let model = try makeRig().model
        model.setClientWhatsApp(.typed("123"))
        model.goNext()
        #expect(model.step == .about)
        #expect(model.clientWhatsAppFailure == .incomplete && model.clientWhatsAppFocusRequest == 1)

        model.setClientWhatsApp(.typed(""))
        #expect(model.clientWhatsAppFailure == nil)
        model.goNext()
        #expect(model.step == .workplace, "the field is optional")
    }

    @Test("The number she typed is stored in her booking setup with the workspace")
    func numberIsStored() async throws {
        let rig = try makeRig()
        rig.model.setClientWhatsApp(.typed("(11) 97777-1234"))
        rig.model.goNext()

        await rig.model.finishAsync()

        #expect(rig.bookingSetup.setup.clientWhatsAppE164 == "+5511977771234")
        #expect(ClientWhatsApp.published(stored: rig.bookingSetup.setup.clientWhatsAppE164, signInPhone: nil)
            == "+5511977771234")
    }

    @Test("Skipping the field stores nothing, so the page behaves as before")
    func skippingStoresNothing() async throws {
        let rig = try makeRig(signInPhone: "+5511987654321")
        await rig.model.finishAsync()
        #expect(rig.bookingSetup.setup.clientWhatsAppE164 == nil)
    }
}
