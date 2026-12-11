//
//  LanguageRegionToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Save in Language and region (toasts.md S37): "Saved" is announced only when her hours moved to the new time zone
/// too; when they stayed stored in the old zone it is a problem toast whose Try again moves them.
@MainActor
@Suite("LanguageRegionViewModel toasts")
struct LanguageRegionToastTests {
    private struct World {
        let booking: FakeBookingSetupRepository
        let bookingSetup: BookingSetupService
        let probe: SettingsToastProbe
        let viewModel: LanguageRegionViewModel
    }

    private func makeWorld() async throws -> World {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        try await repository.save(ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "pt-BR", bookingLocaleIDs: ["pt-BR", "en"], createdAt: TestClock.now
        ))
        let profile = ProfileService(repository: repository)
        await profile.load()
        let booking = FakeBookingSetupRepository()
        await booking.seed(availability: .starter(timeZoneID: "America/Sao_Paulo"))
        let bookingSetup = BookingSetupService(repository: booking, now: { TestClock.now })
        let probe = SettingsToastProbe()
        let viewModel = LanguageRegionViewModel(
            profile: profile, bookingSetup: bookingSetup, regions: try RegionCatalog.loadBundled(),
            phoneZoneID: "America/Sao_Paulo", toasts: probe.service, now: { TestClock.now }
        )
        return World(booking: booking, bookingSetup: bookingSetup, probe: probe, viewModel: viewModel)
    }

    @Test("A new zone saves at once with her hours moved and says so with Undo; Undo puts the old zone back")
    func zoneOffersUndo() async throws {
        let world = try await makeWorld()
        world.viewModel.setTimeZone("America/Manaus")

        await world.viewModel.saveAsync()

        #expect(world.bookingSetup.availability.timeZoneID == "America/Manaus")
        #expect(world.viewModel.saved)
        #expect(world.probe.actionTitle == .undo)
        #expect(world.probe.message?.contains("Manaus") == true)

        world.probe.tapAction()
        #expect(await Wait.untilMain { world.viewModel.draft.timeZoneID == "America/Sao_Paulo" })
        await world.viewModel.saveAsync()
        #expect(world.bookingSetup.availability.timeZoneID == "America/Sao_Paulo")
    }

    @Test("A small change saves at once and says Saved to VoiceOver, with no pill")
    func savedIsAnnounced() async throws {
        let world = try await makeWorld()
        world.viewModel.setUse24Hour(false)

        await world.viewModel.saveAsync()

        #expect(world.viewModel.saved)
        #expect(world.probe.spoken == [SettingsToastText.saved])
        #expect(world.probe.current == nil)
        #expect(world.probe.service.hapticCue?.haptic == .success)
    }

    @Test("Hours left in the old zone are a problem toast, and Try again moves them")
    func hoursNotMovedOffersTryAgain() async throws {
        let world = try await makeWorld()
        await world.booking.setFailsWrites(true)
        world.viewModel.setTimeZone("America/Manaus")

        await world.viewModel.saveAsync()

        #expect(world.viewModel.saved, "the profile itself was saved")
        #expect(world.bookingSetup.availability.timeZoneID == "America/Sao_Paulo")
        #expect(world.probe.kind == .problem)
        #expect(world.probe.current?.feedback == .needsAttention)
        #expect(world.probe.message == LanguageRegionViewModel.hoursNotMovedText)
        #expect(world.probe.actionTitle == .tryAgain)
        #expect(!world.probe.spoken.contains(SettingsToastText.saved), "no false Saved")

        await world.booking.setFailsWrites(false)
        world.probe.tapAction()

        #expect(await Wait.untilMain { world.bookingSetup.availability.timeZoneID == "America/Manaus" })
        #expect(await Wait.untilMain { world.probe.message == SettingsToastText.saved })
        #expect(world.probe.kind == .done)
    }
}
