//
//  ShareLinkViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Share your link (docs/plans/toasts.md S16, S25): Saved and Copied show in place, so they are said to VoiceOver.
@Suite("ShareLinkViewModel toasts")
@MainActor
struct ShareLinkViewModelToastTests {
    private func make(slug: String? = nil) async throws -> (ShareLinkViewModel, SettingsToastProbe) {
        let repository = FakeBookingSetupRepository()
        if let slug {
            var setup = BookingSetup.starter(now: TestClock.now)
            setup.slug = slug
            await repository.seed(setup: setup)
        }
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        let probe = SettingsToastProbe()
        let model = ShareLinkViewModel(
            editor: BookingSetupEditor(service: service), displayName: "Maria Silva", businessName: "Maria Beauty",
            localization: .en, booking: FakeBookingRepository(), clipboard: FakeClipboard(), debounce: .zero,
            copiedDuration: .milliseconds(30), toasts: probe.service
        )
        return (model, probe)
    }

    @Test("Saving the address is said to VoiceOver")
    func addressSaved() async throws {
        let (model, probe) = try await make()
        model.updateDraft("maria-silva")
        await Wait.untilMain { model.status == .available }
        #expect(await model.saveAddress())
        #expect(probe.spoken == [BookingSettingsToast.addressSaved.message] && probe.current == nil)
    }

    @Test("Copying the link says Link copied; copying a text says Copied")
    func copying() async throws {
        let (model, probe) = try await make(slug: "maria-silva")
        model.copyLink()
        model.copyInstagram()
        model.copyWhatsApp()
        #expect(probe.spoken == [SettingsToastText.linkCopied, SettingsToastText.copied, SettingsToastText.copied])
        #expect(probe.service.hapticCue?.haptic == .success && probe.current == nil)
    }
}
