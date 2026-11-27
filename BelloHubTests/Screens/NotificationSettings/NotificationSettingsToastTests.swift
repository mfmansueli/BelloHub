//
//  NotificationSettingsToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A switch that could not be saved (toasts.md S39): it stays where it was, the problem toast replaces the notice at
/// the top of the list, and Try again applies the same change.
@MainActor
@Suite("NotificationSettingsViewModel toasts")
struct NotificationSettingsToastTests {
    @Test("A failed save is a problem toast with Try again, which saves the same change")
    func failedSaveOffersTryAgain() async {
        let suite = "notification-toast-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = FakeNotificationPrefsStore()
        let service = NotificationSettingsService(
            store: store, permissions: PermissionService(provider: FakePermissionProvider(answers: [:])),
            defaults: defaults
        )
        let probe = SettingsToastProbe()
        let viewModel = NotificationSettingsViewModel(
            service: service, settings: FakeSettingsOpener(), toasts: probe.service
        )
        store.failsSaves = true

        viewModel.update { $0.newBookings = false }

        #expect(viewModel.prefs.newBookings, "the switch went back")
        #expect(viewModel.errorMessage == nil, "the toast takes the top notice's place")
        #expect(probe.kind == .problem)
        #expect(probe.message == SettingsToastText.saveFailed)
        #expect(probe.actionTitle == .tryAgain)

        store.failsSaves = false
        probe.tapAction()

        #expect(await Wait.untilMain { !viewModel.prefs.newBookings })
        #expect(store.stored?.newBookings == false)
    }
}
