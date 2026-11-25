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
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeCatalog(),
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

    @Test("Ready says the page is next, and the WhatsApp number when the setup ends with none (ENTRY-01)")
    func readyNextSteps() {
        #expect(ReadyNextSteps.items(whatsAppChoice: nil, signInPhone: "+5511987654321") == [.goOnline])
        #expect(ReadyNextSteps.items(whatsAppChoice: "+5511977771234", signInPhone: nil) == [.goOnline])
        #expect(ReadyNextSteps.items(whatsAppChoice: nil, signInPhone: nil) == [.goOnline, .whatsApp])
        #expect(ReadyNextSteps.items(whatsAppChoice: "", signInPhone: "+5511987654321") == [.goOnline, .whatsApp])
    }

    @Test("With a phone sign-in the field starts with her number; with Apple it starts empty")
    func prefill() throws {
        #expect(try makeRig(signInPhone: "+5511987654321").model.clientWhatsAppText.contains("98765"))
        #expect(try makeRig().model.clientWhatsAppText.isEmpty)
    }

    @Test("A number that cannot be right keeps her on About you with the reason; typing clears it")
    func wrongNumberStops() throws {
        let model = try makeRig().model
        model.setClientWhatsApp("123")
        model.goNext()
        #expect(model.step == .about)
        #expect(model.clientWhatsAppFailure != nil)

        model.setClientWhatsApp("")
        #expect(model.clientWhatsAppFailure == nil)
        model.goNext()
        #expect(model.step == .profession, "the field is optional")
    }

    @Test("The number she typed is stored in her booking setup with the workspace")
    func numberIsStored() async throws {
        let rig = try makeRig()
        rig.model.setClientWhatsApp("(11) 97777-1234")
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
