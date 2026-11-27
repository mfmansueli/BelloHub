//
//  BookingSettingsViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The booking page toasts (docs/plans/toasts.md S16-S20): the pause sheet's toast and its Undo, what VoiceOver hears
/// when bookings open again or the link is copied, and the autosave failures that used to sit at the top of the list.
@Suite("BookingSettingsViewModel toasts")
@MainActor
struct BookingSettingsViewModelToastTests {
    private struct Rig {
        let model: BookingSettingsViewModel
        let service: BookingSetupService
        let repository: FakeBookingSetupRepository
        let probe: SettingsToastProbe
    }

    private func make() async -> Rig {
        let repository = FakeBookingSetupRepository()
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        let probe = SettingsToastProbe()
        let profile = ProfessionalProfile(
            displayName: "Maria Silva", businessName: "Maria Beauty", regionCode: "BR", timeZoneID: "America/Sao_Paulo",
            currencyCode: "BRL", appLocaleID: "pt-BR", createdAt: TestClock.now
        )
        let model = BookingSettingsViewModel(
            service: service, profile: profile, clipboard: FakeClipboard(), copiedDuration: .milliseconds(30),
            toasts: probe.service, now: { TestClock.now }
        )
        await model.loadAsync()
        return Rig(model: model, service: service, repository: repository, probe: probe)
    }

    @Test("Pausing from the sheet says Bookings paused with Undo, and Undo opens bookings again")
    func pauseUndo() async {
        let rig = await make()
        let paused = await rig.model.pause(until: nil)
        #expect(paused && !rig.model.isAccepting)
        #expect(rig.probe.kind == .done && rig.probe.message == BookingSettingsToast.bookingsPaused.message)
        #expect(rig.probe.actionTitle == .undo)

        rig.probe.tapAction()

        // The screen shows it at once; the stored page follows when the write confirms.
        #expect(await Wait.untilMain { rig.model.isAccepting })
        #expect(await Wait.untilMain {
            rig.service.setup.page.acceptingBookings && rig.service.setup.page.pausedUntil == nil
        })
        #expect(await Wait.untilMain { rig.probe.spoken.last == BookingSettingsToast.bookingsOpen.message })
    }

    @Test("A failed pause raises no toast: the sheet stays open with its error")
    func pauseFailure() async {
        let rig = await make()
        await rig.repository.setFailsWrites(true)
        let paused = await rig.model.pause(until: nil)
        #expect(!paused && rig.model.isAccepting && rig.model.saveErrorMessage != nil)
        #expect(rig.probe.current == nil)
    }

    @Test("Opening bookings again is said to VoiceOver, with no pill")
    func resumeAnnounces() async {
        let rig = await make()
        await rig.model.pause(until: nil)
        rig.probe.service.dismiss()
        await rig.model.resume()
        #expect(rig.model.isAccepting)
        #expect(rig.probe.current == nil && rig.probe.spoken.last == BookingSettingsToast.bookingsOpen.message)
    }

    @Test("A switch that could not be saved goes back and offers Try again, which saves the same value")
    func switchFailureTryAgain() async {
        let rig = await make()
        await rig.repository.setFailsWrites(true)
        rig.model.setConfirmNewClients(true)
        #expect(await Wait.untilMain { rig.probe.kind == .problem })
        #expect(rig.probe.message == SettingsToastText.saveFailed && rig.probe.actionTitle == .tryAgain)
        #expect(!rig.model.setup.page.confirmNewClients && rig.model.saveErrorMessage == nil)

        await rig.repository.setFailsWrites(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.service.setup.page.confirmNewClients })
        #expect(rig.model.setup.page.confirmNewClients)
    }

    @Test("A rule that could not be saved goes back and offers Try again, which saves the same rule")
    func ruleFailureTryAgain() async throws {
        let rig = await make()
        await rig.repository.setFailsWrites(true)
        await rig.model.setBuffer(60)
        #expect(rig.model.availability.bufferMinutes == 15 && rig.model.saveErrorMessage == nil)
        #expect(rig.probe.kind == .problem && rig.probe.message == SettingsToastText.saveFailed)
        #expect(rig.probe.actionTitle == .tryAgain)

        await rig.repository.setFailsWrites(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.model.availability.bufferMinutes == 60 })
        let repository = rig.repository
        #expect(await Wait.until { (try? await repository.availability()?.bufferMinutes) == 60 })
    }

    @Test("Copying the link is said to VoiceOver with the success haptic")
    func copyLinkAnnounces() async {
        let rig = await make()
        await rig.model.editor.apply { $0.slug = "maria-silva" }
        rig.model.copyLink()
        #expect(rig.probe.spoken == [SettingsToastText.linkCopied])
        #expect(rig.probe.service.hapticCue?.haptic == .success && rig.probe.current == nil)
    }
}
