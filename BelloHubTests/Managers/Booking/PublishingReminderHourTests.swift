//
//  PublishingReminderHourTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D176: the server sends the client's e-mail reminder at her reminder hour, so a new hour in her settings reaches the
/// server with her availability, without any other change to her page.
@Suite("PublishingService: her reminder hour reaches the server")
@MainActor
struct PublishingReminderHourTests {
    private struct Rig {
        let publishing: PublishingRig
        let settings: NotificationSettingsService
    }

    /// The settings and the publisher share one prefs store and are linked as `AppDependencies` links them.
    private func makeRig() -> Rig {
        let store = InMemoryNotificationPrefsStore()
        let publishing = PublishingRig()
        publishing.source.prefs = store
        let permissions = PermissionService(provider: FakePermissionProvider(answers: [.notifications: .granted]))
        let settings = NotificationSettingsService(store: store, permissions: permissions)
        settings.reminderTimeDidChange = { [weak service = publishing.service] in service?.inputsDidChange() }
        return Rig(publishing: publishing, settings: settings)
    }

    @Test("A new reminder time publishes the availability again with the new hour")
    func changedTimePublishes() async throws {
        let rig = makeRig()
        defer { rig.publishing.cleanUp() }
        rig.publishing.service.start(userID: PublishingRig.userID)
        await rig.publishing.service.goOnlineAsync()
        #expect(await rig.publishing.repository.availabilities.map(\.reminderHourLocal) == [18])

        var prefs = rig.settings.prefs
        prefs.reminderTimeMinutes = 20 * 60 + 30
        try rig.settings.save(prefs)

        let repository = rig.publishing.repository
        #expect(await Wait.until { await repository.availabilities.count == 2 })
        #expect(await rig.publishing.repository.availabilities.last?.reminderHourLocal == 20)
        #expect(await rig.publishing.repository.profiles.count == 1)
    }

    @Test("A change that leaves the reminder time as it was does not touch the page")
    func otherSwitchDoesNotPublish() throws {
        let rig = makeRig()
        defer { rig.publishing.cleanUp() }
        let seen = SeenTimes()
        rig.settings.reminderTimeDidChange = { [settings = rig.settings] in
            seen.minutes.append(settings.prefs.reminderTimeMinutes)
        }

        var prefs = rig.settings.prefs
        prefs.dailySummary.toggle()
        try rig.settings.save(prefs)
        #expect(seen.minutes.isEmpty)

        prefs.reminderTimeMinutes = 19 * 60
        try rig.settings.save(prefs)
        #expect(seen.minutes == [19 * 60])
    }
}

/// The reminder times the settings announced, in order.
@MainActor
private final class SeenTimes {
    var minutes: [Int] = []
}
