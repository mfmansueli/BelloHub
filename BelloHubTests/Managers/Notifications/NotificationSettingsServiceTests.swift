//
//  NotificationSettingsServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D216: her notification choices are kept only in her vault, one per account; the in-memory store is the copy the
/// other services read. The permission and the lock-screen switch stay per device.
@MainActor
@Suite("NotificationSettingsService")
struct NotificationSettingsServiceTests {
    private final class Suite {
        let name = "notification-service-\(UUID().uuidString)"
        lazy var defaults = UserDefaults(suiteName: name) ?? .standard

        func clean() {
            UserDefaults.standard.removePersistentDomain(forName: name)
        }
    }

    private func makeService(
        defaults: UserDefaults, store: InMemoryNotificationPrefsStore = InMemoryNotificationPrefsStore()
    ) -> NotificationSettingsService {
        let permissions = PermissionService(provider: FakePermissionProvider(answers: [.notifications: .granted]))
        return NotificationSettingsService(store: store, permissions: permissions, defaults: defaults)
    }

    private func makeVault() -> VaultService {
        VaultService(repository: InMemoryClientRecordRepository())
    }

    @Test("Her choices go to her vault and the shared copy, never to UserDefaults (D216)")
    func vaultOnly() async throws {
        let suite = Suite()
        defer { suite.clean() }
        let store = InMemoryNotificationPrefsStore()
        let service = makeService(defaults: suite.defaults, store: store)
        let vault = makeVault()
        service.startSharing(vault: vault)

        var prefs = NotificationPrefs.standard
        prefs.dailySummary = !prefs.dailySummary
        try service.save(prefs)
        await service.settleSharing()

        #expect(store.load() == prefs)
        #expect(service.prefsStore.load() == prefs, "the screens read the copy the settings write (R2-02)")
        #expect(UserDefaults.standard.persistentDomain(forName: suite.name)?.isEmpty ?? true)
        let entries = try await #require(vault.repository).sharedEntries(namespace: "account.notificationPrefs")
        #expect(entries.count == 1)
        service.stopSharing()
    }

    @Test("A new iPhone of hers starts from the choices in her vault")
    func newDeviceReadsTheVault() async throws {
        let suite = Suite()
        defer { suite.clean() }
        let vault = makeVault()
        let first = makeService(defaults: suite.defaults)
        first.startSharing(vault: vault)
        var prefs = NotificationPrefs.standard
        prefs.reminderTimeMinutes = 20 * 60
        prefs.birthdays = !prefs.birthdays
        try first.save(prefs)
        await first.settleSharing()
        first.stopSharing()

        let store = InMemoryNotificationPrefsStore()
        let second = makeService(defaults: suite.defaults, store: store)
        #expect(second.prefs == .standard)
        second.startSharing(vault: vault)

        #expect(await Wait.untilMain { second.prefs == prefs })
        #expect(store.load() == prefs, "the scheduler, mailbox and publisher read it too")
        second.stopSharing()
    }

    @Test("An account whose vault has no choices starts from the standard ones, not the last account's")
    func emptyVaultMeansStandard() async throws {
        let suite = Suite()
        defer { suite.clean() }
        let service = makeService(defaults: suite.defaults)
        service.startSharing(vault: makeVault())
        var prefs = NotificationPrefs.standard
        prefs.cancellations = false
        try service.save(prefs)
        await service.settleSharing()
        service.stopSharing()

        service.startSharing(vault: makeVault())

        #expect(await Wait.untilMain { service.prefs == .standard })
        service.stopSharing()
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
        let suite = Suite()
        defer { suite.clean() }
        let service = makeService(defaults: suite.defaults)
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
