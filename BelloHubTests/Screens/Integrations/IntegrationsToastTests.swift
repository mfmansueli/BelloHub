//
//  IntegrationsToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Apple Calendar on and off (toasts.md S35): switching on is announced; a write or a removal the calendar refused,
/// which used to pass in silence, is a problem toast whose Try again repeats the switch.
@MainActor
@Suite("IntegrationsViewModel toasts")
struct IntegrationsToastTests {
    private struct Rig {
        let world: CalendarWorld
        let writer: FakeCalendarEventWriter
        let calendar: CalendarIntegrationService
        let probe: SettingsToastProbe
        let viewModel: IntegrationsViewModel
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
        let suite = "integrations-toast-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.set(enabled, forKey: DefaultsKey.appleCalendarEnabled)
        let writer = FakeCalendarEventWriter()
        let calendar = CalendarIntegrationService(
            provider: FakeCalendarAccess(current: .full), writer: writer, appointments: world.appointments,
            vault: world.vault, defaults: defaults, now: { TestClock.now }
        )
        let probe = SettingsToastProbe()
        let viewModel = IntegrationsViewModel(
            calendar: calendar, messagingChannel: .whatsapp, settings: FakeSettingsOpener(), toasts: probe.service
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

        await rig.viewModel.setAppleCalendarAsync(on: true)

        #expect(rig.writer.events.count == 1)
        #expect(rig.probe.spoken == [IntegrationsViewModel.visitsInCalendarText])
        #expect(rig.probe.current == nil)
    }

    @Test("A write the calendar refused is a problem with Try again, which writes the visits")
    func refusedWriteOffersTryAgain() async throws {
        let rig = try await makeRig(enabled: false)
        defer { rig.tearDown() }
        rig.writer.setFails(true)

        await rig.viewModel.setAppleCalendarAsync(on: true)

        #expect(rig.viewModel.appleCalendarOn, "the switch stays on; the calendar did not follow")
        #expect(rig.probe.kind == .problem)
        #expect(rig.probe.current?.feedback == .needsAttention)
        #expect(rig.probe.message == IntegrationsViewModel.calendarProblemText)
        #expect(rig.probe.actionTitle == .tryAgain)

        rig.writer.setFails(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.writer.events.count == 1 })
        #expect(await Wait.untilMain { rig.probe.spoken.last == IntegrationsViewModel.visitsInCalendarText })
    }

    @Test("A removal the calendar refused is a problem with Try again, which removes it")
    func refusedRemovalOffersTryAgain() async throws {
        let rig = try await makeRig(enabled: true)
        defer { rig.tearDown() }
        rig.writer.setFails(true)

        await rig.viewModel.setAppleCalendarAsync(on: false)

        #expect(!rig.viewModel.appleCalendarOn)
        #expect(rig.probe.kind == .problem)
        #expect(rig.probe.message == IntegrationsViewModel.calendarProblemText)
        #expect(rig.probe.actionTitle == .tryAgain)
        #expect(rig.writer.removals == 0)

        rig.writer.setFails(false)
        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.writer.removals == 1 })
    }
}
