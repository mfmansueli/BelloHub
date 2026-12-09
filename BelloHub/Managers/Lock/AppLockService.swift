//
//  AppLockService.swift
//  BelloHub
//

import Foundation
import Observation

/// The app lock: it clears the vault keys from memory and asks for Face ID or the passcode before the app opens
/// again. The records stay encrypted on disk either way; the lock is what keeps a borrowed or stolen phone from
/// reading them (docs/06-PRIVACY-SECURITY.md section 5).
@MainActor
@Observable
final class AppLockService {
    private(set) var isLocked = false
    private(set) var isAuthenticating = false
    private(set) var failure: UnlockFailure?
    /// D201: the last check found that the key on this iPhone opens none of her records. Until an open proves
    /// otherwise (the right key arrived, or she chose "Continue without them"), nothing publishes or replaces her form
    /// key from this iPhone, so the booking page keeps the key her records and her other iPhone use.
    private(set) var keyOpensNone = false

    private let keyManager: KeyManager
    /// Asked before the app opens: a key that opens none of her records keeps the Locked screen, with the key options.
    /// Nil in previews and tests that do not exercise it (every key then counts as the right one).
    private let keyCheck: (any VaultKeyChecking)?
    private let biometrics: any BiometricAuthenticating
    private let defaults: UserDefaults
    private let now: @Sendable () -> Date
    private var leftAt: Date?

    init(
        keyManager: KeyManager,
        keyCheck: (any VaultKeyChecking)? = nil,
        biometrics: any BiometricAuthenticating = LocalAuthenticationBiometrics(),
        defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.keyManager = keyManager
        self.keyCheck = keyCheck
        self.biometrics = biometrics
        self.defaults = defaults
        self.now = now
    }

    // MARK: - Settings

    /// On unless she turned it off (Privacy and security, S10).
    var isEnabled: Bool {
        defaults.object(forKey: DefaultsKey.lockEnabled) as? Bool ?? true
    }

    var graceSeconds: Int {
        LockPolicy.normalizedGrace(defaults.object(forKey: DefaultsKey.lockGraceSeconds) as? Int)
    }

    var biometryKind: BiometryKind { biometrics.kind }

    /// Privacy and security (7.7) switches the lock off and on. Switching it on locks nothing now: the next return
    /// from the background after the grace period does.
    func setEnabled(_ value: Bool) {
        defaults.set(value, forKey: DefaultsKey.lockEnabled)
    }

    /// One of `LockPolicy.graceOptions`; anything else becomes the default.
    func setGraceSeconds(_ seconds: Int) {
        defaults.set(LockPolicy.normalizedGrace(seconds), forKey: DefaultsKey.lockGraceSeconds)
    }

    // MARK: - Lifecycle

    /// A cold launch of a workspace that is already set up: locked, whatever the grace period says. With the lock
    /// off the vault opens straight away, once its key is known to open her records (locked until then, so the app
    /// never shows for a moment with a key that cannot read it).
    func prepareForLaunch() async {
        failure = nil
        isLocked = true
        guard !isEnabled else {
            keyManager.lock()
            return
        }
        await open()
    }

    /// She just proved who she is with an SMS code, so the vault opens without asking for her face as well.
    func openAfterSignIn() async {
        failure = nil
        await open()
    }

    /// The app left the foreground.
    func sceneDidLeave() {
        guard !isLocked else { return }
        leftAt = now()
    }

    /// The app is back in the foreground: lock if she was away longer than the grace period.
    ///
    /// Only a real trip to the background counts. The system Face ID sheet, Control Center and notification pulls
    /// also turn the scene inactive and active again without a background, and on a real iPhone that happens right
    /// after a successful unlock: treating "no background seen" as "lock" put her in a loop that never reached the
    /// app. The cold launch is locked by `prepareForLaunch`, not here. The time away is used once.
    func sceneDidReturn() {
        guard !isLocked, let leftAt else { return }
        self.leftAt = nil
        if LockPolicy.shouldLock(isEnabled: isEnabled, leftAt: leftAt, now: now(), graceSeconds: graceSeconds) {
            lockNow()
        }
    }

    /// The keys were installed outside the Locked screen (a setup's own, `KeyManager.prepare`): the check an unlock
    /// makes, before the app opens. A key that opens none of her records leaves memory and Locked shows why (D201).
    func verifyKeyOpensVault() async {
        guard let keyCheck, keyManager.status == .unlocked, await !keyCheck.keyOpensVault() else { return }
        keyManager.lock()
        keyOpensNone = true
        failure = .keyMismatch
        isLocked = true
    }

    /// "Continue without them" on Locked (D201): she goes on with the key this iPhone has, after Face ID or the
    /// passcode (the Locked screen may have waited in the background). The records it cannot open stay in the vault,
    /// sealed, and are left out of her lists; nothing is erased or sealed again.
    func openKeepingSealedRecords() async {
        guard isLocked, failure == .keyMismatch, !isAuthenticating, let keyCheck else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let reason = String(interface: LocalizedStringResource(
            "locked.reason", defaultValue: "Open your clients and records."
        ))
        switch await biometrics.authenticate(reason: reason) {
        case .success, .unavailable:
            do {
                try keyManager.unlock()
            } catch {
                failure = .keyMissing
                return
            }
            keyCheck.acceptCurrentKey()
            await open()
        case .cancelled:
            break
        case .failed:
            failure = .notRecognized
        }
    }

    /// "Hand back" and "Continue" in client mode (P4, D240): she proves it is her with Face ID or the passcode before her
    /// iPhone leaves the client's form. The app stays open either way (the vault keys are not touched); only a yes lets
    /// her back. An iPhone with no passcode cannot ask, so it lets her back, as the lock itself does.
    func confirmOwner() async -> Bool {
        guard !isAuthenticating else { return false }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let reason = String(interface: LocalizedStringResource(
            "clientMode.handBack.reason", defaultValue: "Go back to your records."
        ))
        switch await biometrics.authenticate(reason: reason) {
        case .success, .unavailable: return true
        case .cancelled, .failed: return false
        }
    }

    func lockNow() {
        keyManager.lock()
        failure = nil
        isLocked = true
    }

    /// Sign-out: the next session starts unlocked (its own sign-in proves who she is). Without this, a lock left from
    /// the previous session put the next professional's onboarding behind the Locked screen, since the lock wins over
    /// the setup in `RootGate`. The keys are already out of memory (`KeyManager.lock`).
    func clearForSignOut() {
        failure = nil
        leftAt = nil
        isLocked = false
    }

    /// The vault holds records but this iPhone has no key for them: the Locked screen waits for it (iCloud Keychain)
    /// instead of opening a vault that cannot read them.
    func requireRestore() {
        keyManager.lock()
        failure = .keyMissing
        isLocked = true
    }

    /// Asks for Face ID or the passcode and opens the vault. Safe to call from a button and from `.task`: a second
    /// call while the first is on screen does nothing.
    func unlock() async {
        guard isLocked, !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let reason = String(interface: LocalizedStringResource(
            "locked.reason", defaultValue: "Open your clients and records."
        ))
        let result = await biometrics.authenticate(reason: reason)
        switch result {
        case .success, .unavailable:
            await open()
        case .cancelled:
            break
        case .failed:
            failure = .notRecognized
        }
    }

    /// Reads the key and opens, unless it opens none of her records: then the key leaves memory again and the Locked
    /// screen waits for hers (Unlock reads the Keychain again when it arrives from iCloud), or she continues without.
    /// Nothing is sealed with a key that is not hers, so her other iPhone can still read everything.
    private func open() async {
        do {
            try keyManager.unlock()
        } catch {
            failure = .keyMissing
            return
        }
        if let keyCheck, await !keyCheck.keyOpensVault() {
            keyManager.lock()
            keyOpensNone = true
            failure = .keyMismatch
            isLocked = true
            return
        }
        keyOpensNone = false
        failure = nil
        leftAt = nil
        isLocked = false
    }
}
