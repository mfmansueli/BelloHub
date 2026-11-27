//
//  NotificationSettingsServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("NotificationSettingsService")
struct NotificationSettingsServiceTests {
    private func makeService(defaults: UserDefaults) -> NotificationSettingsService {
        let permissions = PermissionService(provider: FakePermissionProvider(answers: [.notifications: .granted]))
        return NotificationSettingsService(permissions: permissions, defaults: defaults)
    }

    @Test("Without an explicit store the switches live in the given defaults suite, never in the standard one")
    func storeFollowsTheDefaultsSuite() throws {
        let suite = "notification-service-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        var prefs = NotificationPrefs.standard
        prefs.dailySummary = true
        try makeService(defaults: defaults).save(prefs)

        #expect(defaults.data(forKey: DefaultsKey.notificationPrefs) != nil)
        #expect(makeService(defaults: defaults).prefs.dailySummary)
        let fresh = try #require(UserDefaults(suiteName: "\(suite)-other"))
        defer { fresh.removePersistentDomain(forName: "\(suite)-other") }
        #expect(makeService(defaults: fresh).prefs == .standard)
    }

    @Test("The store the screens read is the one the settings write (R2-02: Home, Alerts and the queue)")
    func screensReadTheSettingsStore() throws {
        let suite = "notification-service-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let service = makeService(defaults: defaults)

        var prefs = NotificationPrefs.standard
        prefs.dailySummary = !prefs.dailySummary
        try service.save(prefs)

        #expect(service.prefsStore.load() == prefs)
        #expect(DefaultsNotificationPrefsStore(defaults: defaults).load() == prefs)
    }

    @Test("Screens built without the session keep the prefs in memory, starting from the standard ones")
    func inMemoryStore() throws {
        let store = InMemoryNotificationPrefsStore()
        #expect(store.load() == .standard)
        var prefs = NotificationPrefs.standard
        prefs.dailySummary = !prefs.dailySummary
        try store.save(prefs)
        #expect(store.load() == prefs)
    }

    @Test("A saved change and every session start tell the server what its pushes follow (SET-02)")
    func sendsToServer() throws {
        let suite = "notification-service-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let service = makeService(defaults: defaults)
        let sender = RecordingPrefsSender()
        service.serverPrefs = sender
        service.timeZone = { TimeZone(identifier: "Asia/Kolkata") ?? .current }

        var prefs = NotificationPrefs.standard
        prefs.cancellations = false
        try service.save(prefs)
        service.sendToServer()

        #expect(sender.sent.count == 2)
        #expect(sender.sent.allSatisfy { !$0.cancellations && $0.newBookings && $0.timeZoneID == "Asia/Kolkata" })
    }
}

@MainActor
private final class RecordingPrefsSender: NotificationPrefsSending {
    private(set) var sent: [ServerNotificationPrefs] = []

    func sendNotificationPrefs(_ prefs: ServerNotificationPrefs) {
        sent.append(prefs)
    }
}
