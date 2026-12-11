//
//  IPhoneCalendarToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// iPhone Calendar's "Show my appointments" on and off (toasts.md S35): switching on is announced; a write or a
/// removal the calendar refused,
/// which used to pass in silence, is a problem toast whose Try again repeats the switch.
@MainActor
@Suite("IPhoneCalendarViewModel toasts")
struct IPhoneCalendarToastTests {
    private struct Rig {
        let world: CalendarWorld
        let writer: FakeCalendarEventWriter
        let calendar: CalendarIntegrationService
        let probe: SettingsToastProbe
        let viewModel: IPhoneCalendarViewModel
        let defaults: UserDefaults
        let suite: String

        @MainActor
        func tearDown() {
            calendar.stopListening()
            defaults.removePersistentDomain(forName: suite)
        }
    }

    private func makeRig(enabled: Bool) async throws -> Rig {
        let world = try await CalendarWorld.make()
        let suite = "iphone-calendar-toast-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.set(enabled, forKey: DefaultsKey.appleCalendarEnabled)
        let writer = FakeCalendarEventWriter()
        let calendar = CalendarIntegrationService(
            provider: FakeCalendarAccess(current: .full), writer: writer, appointments: world.appointments,
            vault: world.vault, defaults: defaults, now: { TestClock.now }
        )
        let probe = SettingsToastProbe()
        let viewModel = IPhoneCalendarViewModel(
            calendar: calendar,
            notifications: NotificationSettingsService(permissions: PermissionService(), defaults: defaults),
            settings: FakeSettingsOpener(), toasts: probe.service
        )
        try await world.appointments.book(
            makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-02 10:00"))
        )
        return Rig(
            world: world, writer: writer, calendar: calendar, probe: probe, viewModel: viewModel, defaults: defaults,
            suite: suite
        )
    }

    @Test("Switching on writes the visits and says so to VoiceOver, with no pill")
    func onIsAnnounced() async throws {
        let rig = try await makeRig(enabled: false)
        defer { rig.tearDown() }

        await rig.viewModel.setShowsAppointmentsAsync(true)

        #expect(rig.writer.events.count == 1)
        #expect(rig.probe.spoken == [IPhoneCalendarViewModel.visitsInCalendarText])
        #expect(rig.probe.current == nil)
    }

    @Test("A write the calendar refused is a problem with Try again, which writes the visits")
    func refusedWriteOffersTryAgain() async throws {
        let rig = try await makeRig(enabled: false)
        defer { rig.tearDown() }
        rig.writer.setFails(true)

        await rig.viewModel.setShowsAppointmentsAsync(true)

        #expect(rig.viewModel.showsAppointments, "the switch stays on; the calendar did not follow")
        #expect(rig.probe.kind == .problem)
        #expect(rig.probe.current?.feedback == .needsAttention)
        #expect(rig.probe.message == IPhoneCalendarViewModel.calendarProblemText)
        #expect(rig.probe.actionTitle == .tryAgain)

        rig.writer.setFails(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.writer.events.count == 1 })
        #expect(await Wait.untilMain { rig.probe.spoken.last == IPhoneCalendarViewModel.visitsInCalendarText })
    }

    @Test("A removal the calendar refused is a problem with Try again, which removes it")
    func refusedRemovalOffersTryAgain() async throws {
        let rig = try await makeRig(enabled: true)
        defer { rig.tearDown() }
        rig.writer.setFails(true)

        await rig.viewModel.setShowsAppointmentsAsync(false)

        #expect(!rig.viewModel.showsAppointments)
        #expect(rig.probe.kind == .problem)
        #expect(rig.probe.message == IPhoneCalendarViewModel.calendarProblemText)
        #expect(rig.probe.actionTitle == .tryAgain)
        #expect(rig.writer.removals == 0)

        rig.writer.setFails(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.writer.removals == 1 })
    }
}
