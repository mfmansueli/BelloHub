//
//  AvailabilityViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Availability toasts (docs/plans/toasts.md S06-S15): what she sees after a sheet closes, Undo of a delete, and
/// the failures that used to be silent.
@Suite("AvailabilityViewModel toasts")
@MainActor
struct AvailabilityViewModelToastTests {
    private struct Rig {
        let model: AvailabilityViewModel
        let repository: FakeBookingSetupRepository
        let probe: SettingsToastProbe
    }

    private func make(
        stored: AvailabilitySettings? = makeAvailability(), appointments: AppointmentService? = nil
    ) async -> Rig {
        let repository = FakeBookingSetupRepository()
        if let stored { await repository.seed(availability: stored) }
        let service = BookingSetupService(repository: repository, now: { TestClock.now })
        let probe = SettingsToastProbe()
        let model = AvailabilityViewModel(
            service: service, timeZoneID: "America/Sao_Paulo", appointments: appointments,
            toasts: probe.service, now: { TestClock.now }
        )
        await model.loadAsync()
        return Rig(model: model, repository: repository, probe: probe)
    }

    private func makeVacation() -> DayOff {
        DayOff(
            id: UUID(), startDate: TestClock.date("2026-12-22 10:00"), endDate: TestClock.date("2027-01-05 10:00"),
            kind: .vacation
        )
    }

    @Test("Saving a day's hours says Hours saved")
    func hoursSaved() async {
        let rig = await make()
        let issue = await rig.model.saveStretches(of: 2, [StretchDraft(startMinutes: 600, endMinutes: 900)])
        #expect(issue == nil)
        #expect(rig.probe.kind == .done && rig.probe.message == AvailabilityToast.hoursSaved.message)
        #expect(rig.probe.actionTitle == nil)
    }

    @Test("A break deleted from its sheet offers Undo, which puts the same break back")
    func breakDeleteUndo() async throws {
        let rig = await make()
        let lunch = BreakRule(weekday: nil, startMinutes: 720, endMinutes: 780, label: "Lunch")
        _ = await rig.model.saveBreak(lunch, at: nil, fallbackLabel: "Break")
        #expect(rig.probe.message == AvailabilityToast.breakSaved.message)

        let before = rig.model.settings.breaks
        guard let index = before.firstIndex(of: lunch) else {
            Issue.record("the break was not saved")
            return
        }
        await rig.model.deleteBreak(at: index)
        #expect(!rig.model.settings.breaks.contains(lunch))
        #expect(rig.probe.message == AvailabilityToast.breakDeleted.message && rig.probe.actionTitle == .undo)

        rig.probe.tapAction()
        #expect(await Wait.untilMain { rig.model.settings.breaks == before }, "the same break, back in its place")
        let repository = rig.repository
        #expect(await Wait.until { (try? await repository.availability()?.breaks) == before })
    }

    @Test("A day off deleted from its sheet offers Undo; the swiped one, already confirmed, does not")
    func dayOffDeleteUndo() async {
        let rig = await make()
        let vacation = makeVacation()
        _ = await rig.model.saveDayOff(vacation)
        #expect(rig.probe.message == AvailabilityToast.dayOffSaved.message)

        await rig.model.deleteDayOff(id: vacation.id, offersUndo: true)
        #expect(rig.probe.message == AvailabilityToast.dayOffDeleted.message && rig.probe.actionTitle == .undo)
        rig.probe.tapAction()
        #expect(await Wait.untilMain { rig.model.upcomingDaysOff.map(\.id) == [vacation.id] })

        await rig.model.deleteDayOff(id: vacation.id)
        #expect(rig.model.upcomingDaysOff.isEmpty)
        #expect(rig.probe.message == AvailabilityToast.dayOffDeleted.message && rig.probe.actionTitle == nil)
    }

    @Test("A failed switch goes back and says so with Try again, which saves the same change")
    func autosaveFailureTryAgain() async throws {
        let rig = await make()
        let wasOpen = AvailabilityEditor.isOpen(1, in: rig.model.settings)
        await rig.repository.setFailsWrites(true)
        await rig.model.setDay(1, open: !wasOpen)

        #expect(AvailabilityEditor.isOpen(1, in: rig.model.settings) == wasOpen)
        #expect(rig.model.saveErrorMessage == nil, "the toast replaces the notice at the top")
        #expect(rig.model.lastSaveFailed)
        #expect(rig.probe.kind == .problem && rig.probe.message == SettingsToastText.saveFailed)
        #expect(rig.probe.actionTitle == .tryAgain)

        await rig.repository.setFailsWrites(false)
        rig.probe.tapAction()
        #expect(await Wait.untilMain { AvailabilityEditor.isOpen(1, in: rig.model.settings) != wasOpen })
        #expect(!rig.model.lastSaveFailed)
    }

    @Test("When the booked visits cannot be read, the change waits instead of being saved blind (S15)")
    func unreadableAgendaBlocksTheSave() async throws {
        let unreadable = AppointmentService(vault: VaultService(repository: nil))
        let rig = await make(appointments: unreadable)
        let before = rig.model.settings
        await rig.model.setDay(3, open: false)

        #expect(rig.model.settings == before)
        #expect(await rig.repository.writeCount == 0)
        #expect(rig.model.pendingChange == nil)
        #expect(rig.probe.kind == .problem && rig.probe.message == AvailabilityToast.visitsUnchecked.message)
        #expect(rig.probe.actionTitle == .tryAgain)
    }

    @Test("Restoring a break puts it back at its place and never twice")
    func restoringBreakRule() {
        var settings = makeAvailability()
        let first = BreakRule(weekday: nil, startMinutes: 600, endMinutes: 615, label: "A")
        let second = BreakRule(weekday: 2, startMinutes: 720, endMinutes: 780, label: "B")
        settings.breaks = [second]
        let restored = AvailabilityEditor.restoringBreak(first, at: 0, in: settings)
        #expect(restored.breaks == [first, second])
        #expect(AvailabilityEditor.restoringBreak(first, at: 0, in: restored) == restored)
        #expect(AvailabilityEditor.restoringBreak(first, at: 9, in: settings).breaks == [second, first])
    }
}
