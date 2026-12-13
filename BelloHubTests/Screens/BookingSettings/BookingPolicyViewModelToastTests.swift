//
//  BookingPolicyViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The policy screens' autosave failures (docs/plans/toasts.md S21, S22): the control goes back, the toast says so with
/// Try again, and Try again saves the value she chose.
@Suite("BookingPolicyViewModel toasts")
@MainActor
struct BookingPolicyViewModelToastTests {
    private struct Rig {
        let editor: BookingSetupEditor
        let service: BookingSetupService
        let repository: FakeBookingSetupRepository
        let probe: SettingsToastProbe
    }

    private func make() async throws -> Rig {
        let repository = FakeBookingSetupRepository()
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        return Rig(
            editor: BookingSetupEditor(service: service), service: service, repository: repository,
            probe: SettingsToastProbe()
        )
    }

    @Test("Cancellations: a failed change offers Try again, which saves the same window")
    func cancelFailure() async throws {
        let rig = try await make()
        let model = BookingPolicyViewModel(
            editor: rig.editor, localization: .en, professionalName: "Maria", toasts: rig.probe.service
        )
        await rig.repository.setFailsWrites(true)
        model.setFreeWindow(72)
        #expect(await Wait.untilMain { rig.probe.kind == .problem })
        #expect(rig.probe.message == SettingsToastText.saveFailed && rig.probe.actionTitle == .tryAgain)
        #expect(model.cancellation.freeWindowHours == CancellationPolicy.standard.freeWindowHours)
        #expect(model.errorMessage == nil, "the toast takes the place of the notice")

        await rig.repository.setFailsWrites(false)
        rig.probe.tapAction()

        let service = rig.service
        #expect(await Wait.untilMain { service.setup.cancellation.freeWindowHours == 72 })
    }

    @Test("No-show protection: a failed change offers Try again, which saves the same limit")
    func noShowFailure() async throws {
        let rig = try await make()
        let model = BookingPolicyViewModel(
            editor: rig.editor, localization: .en, professionalName: "Maria", toasts: rig.probe.service
        )
        await rig.repository.setFailsWrites(true)
        model.setLimit(5)
        #expect(await Wait.untilMain { rig.probe.kind == .problem })
        #expect(rig.probe.message == SettingsToastText.saveFailed && rig.probe.actionTitle == .tryAgain)
        #expect(model.noShow.limit == NoShowPolicy.standard.limit && model.errorMessage == nil)

        await rig.repository.setFailsWrites(false)
        rig.probe.tapAction()

        let service = rig.service
        #expect(await Wait.untilMain { service.setup.noShow.limit == 5 })
    }

    @Test("Try again that fails again says so again")
    func failsTwice() async throws {
        let rig = try await make()
        let model = BookingPolicyViewModel(
            editor: rig.editor, localization: .en, professionalName: "Maria", toasts: rig.probe.service
        )
        await rig.repository.setFailsWrites(true)
        model.setProtection(false)
        #expect(await Wait.untilMain { rig.probe.kind == .problem })
        rig.probe.tapAction()
        #expect(rig.probe.current == nil)
        #expect(await Wait.untilMain { rig.probe.kind == .problem })
        #expect(model.noShow.isOn && rig.service.setup.noShow.isOn)
    }
}
