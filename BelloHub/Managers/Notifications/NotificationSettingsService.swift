//
//  NotificationSettingsService.swift
//  BelloHub
//

import Foundation
import Observation

/// Her notification choices (7.4) and the system permission behind them, shared so the settings screen and, in S6,
/// the local scheduler read the same values. The scheduling itself is not here (S6 "home" owns it): this is the
/// model and the permission flow only. The published value changes only after the store confirmed the write; then
/// the part the server's pushes follow goes to the server (SET-02, `sendToServer`).
///
/// The choices are hers, not one device's (D210): while she is signed in they are also kept in her vault
/// (`startSharing`), so a reminder hour set on one device is the hour on all of them and two devices never send the
/// server different ones. The lock-screen switch stays per device.
@MainActor
@Observable
final class NotificationSettingsService {
    private(set) var prefs: NotificationPrefs
    private(set) var hideNamesOnLockScreen: Bool

    private let store: any NotificationPrefsStoring
    private let permissions: PermissionService
    private let defaults: UserDefaults
    /// SET-02: where the choices the server's pushes follow go (`BookingSyncService`), wired by `AppDependencies`.
    @ObservationIgnored weak var serverPrefs: (any NotificationPrefsSending)?
    /// Called after a save that changed her reminder time: the booking server sends the client's e-mail reminder at
    /// that hour, and it learns it with her availability (`PublishingService.inputsDidChange`, wired by
    /// `AppDependencies`).
    @ObservationIgnored var reminderTimeDidChange: (@MainActor () -> Void)?
    /// Her iPhone's time zone, read when the choices are sent (quiet hours are her own night).
    @ObservationIgnored var timeZone: @MainActor () -> TimeZone = { .current }
    @ObservationIgnored private var shared: SharedValueList<NotificationPrefs>?
    private static let sharedKey = "prefs"

    /// `store` defaults to the JSON store in the same `defaults` suite, so a UI-test launch (its own suite, wiped at
    /// every start) and the account deletion (which clears that suite) never see another run's switches.
    init(
        store: (any NotificationPrefsStoring)? = nil,
        permissions: PermissionService,
        defaults: UserDefaults = .standard
    ) {
        self.store = store ?? DefaultsNotificationPrefsStore(defaults: defaults)
        self.permissions = permissions
        self.defaults = defaults
        prefs = self.store.load()
        hideNamesOnLockScreen = Self.hidesNames(in: defaults)
    }

    /// "Hide names in Apple Calendar" (on until she switches it off, PRIV-02): the Apple Calendar write-through is the
    /// only reader, since notifications never carry names; the iPhone shows the next event on the lock screen too.
    nonisolated static func hidesNames(in defaults: UserDefaults) -> Bool {
        defaults.object(forKey: DefaultsKey.hideNamesOnLockScreen) as? Bool ?? true
    }

    /// Where her choices are kept, for the screens that read them while building their lists (Home, Alerts, the
    /// follow-up queue): the same store, so they never read another defaults suite than the one the settings write.
    var prefsStore: any NotificationPrefsStoring { store }

    // MARK: - Permission

    var permissionStatus: PermissionStatus { permissions.status(of: .notifications) }

    func refreshPermission() async {
        await permissions.refresh()
    }

    /// Shows the system dialog once; afterwards the only way is Settings.
    @discardableResult
    func requestPermission() async -> PermissionStatus {
        await permissions.request(.notifications)
    }

    // MARK: - Preferences

    func save(_ updated: NotificationPrefs) throws {
        try apply(updated)
        shared?.set([Self.sharedKey: updated])
    }

    /// Keeps her choices in step with her vault while she is signed in: the first time, this device's choices go in;
    /// afterwards a change from her other device arrives here as if she made it.
    func startSharing(vault: VaultService) {
        let list = SharedValueList<NotificationPrefs>(namespace: "account.notificationPrefs", vault: vault) { Date() }
        shared = list
        list.start(migrating: [Self.sharedKey: prefs]) { [weak self] values in
            guard let self, let arrived = values[Self.sharedKey], arrived != self.prefs else { return }
            try? self.apply(arrived)
        }
    }

    func stopSharing() {
        shared?.stop()
        shared = nil
    }

    /// Waits until her last change is in the vault (tests).
    func settleSharing() async {
        await shared?.settle()
    }

    private func apply(_ updated: NotificationPrefs) throws {
        try store.save(updated)
        let reminderMoved = updated.reminderTimeMinutes != prefs.reminderTimeMinutes
        prefs = updated
        sendToServer()
        if reminderMoved { reminderTimeDidChange?() }
    }

    /// Tells the booking server her "New bookings" and "Cancellations" switches and quiet hours (SET-02), so its pushes
    /// follow them. Sent after every change and at every start of the session; the queue drops a repeat.
    func sendToServer() {
        serverPrefs?.sendNotificationPrefs(ServerNotificationPrefs(prefs: prefs, timeZone: timeZone()))
    }

    /// Privacy and security's switch: notifications say "A client" instead of a name (docs/06 section 4.4).
    func setHideNamesOnLockScreen(_ value: Bool) {
        defaults.set(value, forKey: DefaultsKey.hideNamesOnLockScreen)
        hideNamesOnLockScreen = value
    }
}
