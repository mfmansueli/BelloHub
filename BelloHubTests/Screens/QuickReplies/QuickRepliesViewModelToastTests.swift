//
//  QuickRepliesViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Quick replies results (docs/plans/toasts.md S48, S49): the editor stays open on Save and Reset, so they are
/// said to VoiceOver with the success haptic and no pill; a delete closes the sheet, so a toast says it.
@Suite("QuickRepliesViewModel toasts")
@MainActor
struct QuickRepliesViewModelToastTests {
    private struct Rig {
        let model: QuickRepliesViewModel
        let repository: FakeBookingSetupRepository
        let probe: SettingsToastProbe
    }

    private func make() async -> Rig {
        let repository = FakeBookingSetupRepository()
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        let probe = SettingsToastProbe()
        let profile = ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "en", createdAt: TestClock.now
        )
        let model = QuickRepliesViewModel(
            service: service, profile: profile, toasts: probe.service, now: { TestClock.now }
        )
        await model.loadAsync()
        return Rig(model: model, repository: repository, probe: probe)
    }

    @Test("Saving a reply is announced as Saved with the success haptic, and no pill covers the sheet")
    func saveAnnounces() async throws {
        let rig = await make()
        let late = try #require(rig.model.replies.first { $0.builtIn == .late })

        _ = try #require(await rig.model.save(late, title: "Late", text: "Hi {name}, 10 minutes late."))

        #expect(rig.probe.spoken == [SettingsToastText.saved])
        #expect(rig.probe.service.hapticCue?.haptic == .success)
        #expect(rig.probe.current == nil)
    }

    @Test("Adding a reply of her own is announced the same way")
    func addAnnounces() async throws {
        let rig = await make()
        _ = try #require(await rig.model.add(title: "Thanks", text: "Thank you {name}!"))
        #expect(rig.probe.spoken == [SettingsToastText.saved] && rig.probe.current == nil)
    }

    @Test("Putting a built-in reply back is announced as Back to the original")
    func resetAnnounces() async throws {
        let rig = await make()
        let late = try #require(rig.model.replies.first { $0.builtIn == .late })
        let edited = try #require(await rig.model.save(late, title: "X", text: "Changed"))

        _ = try #require(await rig.model.resetToOriginal(edited))

        #expect(rig.probe.spoken.last == QuickRepliesViewModel.resetText)
        #expect(rig.probe.current == nil)
    }

    @Test("Deleting her own reply says Quick reply deleted, with no Undo (she confirmed it)")
    func deleteToasts() async throws {
        let rig = await make()
        let own = try #require(await rig.model.add(title: "Thanks", text: "Thank you {name}!"))

        #expect(await rig.model.delete(own))

        #expect(rig.probe.kind == .done && rig.probe.message == QuickRepliesViewModel.deletedText)
        #expect(rig.probe.actionTitle == nil)
    }

    @Test("A save the store refuses says nothing to VoiceOver as if it worked; the sheet's notice says it")
    func failedSaveIsNotAnnounced() async throws {
        let rig = await make()
        let late = try #require(rig.model.replies.first { $0.builtIn == .late })
        await rig.repository.setFailsWrites(true)

        #expect(await rig.model.save(late, title: "Late", text: "Changed") == nil)

        #expect(rig.probe.spoken.isEmpty && rig.probe.current == nil)
        #expect(rig.model.saveErrorMessage != nil)
    }
}
