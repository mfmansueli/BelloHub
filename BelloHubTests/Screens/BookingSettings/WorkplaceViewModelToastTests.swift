//
//  WorkplaceViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Where you work (docs/plans/toasts.md S23): the Save label already says Saved, so the result is said to VoiceOver.
@Suite("WorkplaceViewModel toasts")
@MainActor
struct WorkplaceViewModelToastTests {
    private struct Rig {
        let model: WorkplaceViewModel
        let probe: SettingsToastProbe
        let repository: FakeBookingSetupRepository
    }

    private func make() async throws -> Rig {
        let repository = FakeBookingSetupRepository()
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        let probe = SettingsToastProbe()
        let model = WorkplaceViewModel(
            editor: BookingSetupEditor(service: service), businessRegion: "BR", toasts: probe.service
        )
        model.street = "Rua Augusta 1200"
        model.city = "São Paulo"
        return Rig(model: model, probe: probe, repository: repository)
    }

    @Test("Saving and removing the address are said to VoiceOver, with no pill")
    func announces() async throws {
        let rig = try await make()
        let (model, probe, _) = (rig.model, rig.probe, rig.repository)
        #expect(await model.saveAsync())
        #expect(probe.spoken == [BookingSettingsToast.workplaceSaved.message] && probe.current == nil)
        #expect(await model.removeAsync())
        #expect(probe.spoken.last == BookingSettingsToast.workplaceRemoved.message && probe.current == nil)
    }

    @Test("A failed save says nothing to VoiceOver: the notice of the open form says it")
    func failureStaysInTheForm() async throws {
        let rig = try await make()
        let (model, probe, repository) = (rig.model, rig.probe, rig.repository)
        await repository.setFailsWrites(true)
        #expect(await model.saveAsync() == false)
        #expect(probe.spoken.isEmpty && model.errorMessage != nil)
    }
}
