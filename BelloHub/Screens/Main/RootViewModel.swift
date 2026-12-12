//
//  RootViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Walks the app through its stages: reads the saved session, decides when the lock applies and loads her profile
/// once the vault is open. `RootView` stays a thin switch over `stage`.
@MainActor
@Observable
final class RootViewModel {
    private(set) var signInMode: SignInMode?

    private let session: SessionService
    private let appLock: AppLockService
    private let keyManager: KeyManager
    private let profile: ProfileService
    private let vault: VaultService
    /// Called with her user id while her session still exists, it reads what her last call to the server needs and
    /// returns that call, which the sign-out sends once the app has left her session: the push token leaves the server
    /// (ENTRY-ACCOUNT-07). Nil when there is nothing to send.
    private let farewell: @MainActor (String) -> (@MainActor () async -> Void)?
    /// D346: whether her account already has a vault key (a seed fingerprint on the server), so a new iPhone never
    /// starts a second one; nil when the server could not say.
    private let accountHasKey: @MainActor (String) async -> Bool?

    init(
        session: SessionService, appLock: AppLockService, keyManager: KeyManager, profile: ProfileService,
        vault: VaultService, farewell: @escaping @MainActor (String) -> (@MainActor () async -> Void)? = { _ in nil },
        accountHasKey: @escaping @MainActor (String) async -> Bool? = { _ in nil }
    ) {
        self.session = session
        self.appLock = appLock
        self.keyManager = keyManager
        self.profile = profile
        self.vault = vault
        self.farewell = farewell
        self.accountHasKey = accountHasKey
    }

    var stage: RootStage {
        RootGate.stage(
            sessionState: session.state, hasCompletedSetup: session.hasCompletedSetup,
            isLocked: appLock.isLocked, signInMode: signInMode, workspaceOwnerID: session.workspaceOwnerID,
            deletedElsewhere: session.wasDeletedElsewhere
        )
    }

    // MARK: - Launch

    /// Reads the saved session. A set-up workspace starts locked; a setup in progress gets its vault keys back, so
    /// what she saves next (her profile, an import on Ready) can be sealed.
    func start() async {
        await session.restore()
        guard session.user != nil, !holdsOtherWorkspace else { return }
        if session.hasCompletedSetup {
            await appLock.prepareForLaunch()
            if !appLock.isLocked { await profile.load() }
        } else {
            await prepareKeysForSetup()
        }
    }

    // MARK: - Welcome and sign-in

    func choose(_ mode: SignInMode) {
        signInMode = mode
    }

    func backToWelcome() {
        signInMode = nil
    }

    /// The code was accepted. A returning professional goes into her workspace; a new one gets a vault key first, and
    /// then the onboarding.
    func didSignIn() async {
        signInMode = nil
        // A copy dropped after this iPhone was removed (D345) opens again now, and her records come back from iCloud.
        vault.reopen()
        // Another professional's workspace: no key is read and nothing loads until it is erased or she leaves (D-B).
        guard !holdsOtherWorkspace else { return }
        if session.hasCompletedSetup {
            await appLock.openAfterSignIn()
            await profile.load()
        } else {
            // A phone that has never had a key creates one now, but only while the vault holds nothing sealed. On her
            // second iPhone (same Apple Account) her records arrive from iCloud (D102) before her key arrives from
            // iCloud Keychain: a key made here then opened none of them and could take the place of hers in iCloud
            // Keychain (owner's iPhone 15 Pro, 2026-12-07). Then Locked waits for her key.
            await prepareKeysForSetup()
        }
    }

    // MARK: - Another workspace (D-B)

    private var holdsOtherWorkspace: Bool { stage == .otherWorkspace }

    /// The other professional's workspace was erased from this iPhone (`AccountService.eraseWorkspaceOnThisIPhone`):
    /// she starts her own setup with a fresh key.
    func didEraseOtherWorkspace() async {
        session.reloadWorkspaceFlags()
        guard session.user != nil, !holdsOtherWorkspace else { return }
        prepareKeys(createIfMissing: true)
        session.claimWorkspace()
    }

    // MARK: - Deleted on another device (L3)

    /// "Got it" on "Account deleted on another device": what is left of the deleted account on this iPhone goes
    /// (vault, key, its settings), as on the device that deleted it, and she is back at the start. A wipe that fails
    /// still ends the session: the workspace flags it leaves behind make the next sign-in offer to erase it (D-B).
    func leaveDeletedAccount(erase: () async throws -> Void) async {
        try? await erase()
        session.reloadWorkspaceFlags()
        signOut()
    }

    // MARK: - Setup and lock

    /// The setup ended: her own, or "Open my workspace" with the records that arrived from iCloud (D102). Those may be
    /// sealed with her other iPhone's key, so the key here is checked before the app opens (D201): a key that opens
    /// none of them leaves memory and Locked asks for hers instead of an app that cannot read her clients.
    func didFinishSetup() async {
        await appLock.verifyKeyOpensVault()
        session.completeSetup()
    }

    /// The setup saved her workspace but not its booking-page part (E11). Held here because the setup's screen is gone
    /// by the time Home appears, and the stage change clears every toast; `RootView` takes it on arrival.
    private(set) var bookingSetupNotSaved = false

    func noteBookingSetupNotSaved() {
        bookingSetupNotSaved = true
    }

    /// True once, on the arrival in the app after a setup whose booking-page part did not save.
    func takeBookingSetupNotice() -> Bool {
        defer { bookingSetupNotSaved = false }
        return bookingSetupNotSaved
    }

    /// The Locked screen opened the vault.
    func didUnlock() async {
        await profile.load()
    }

    // MARK: - Scene

    /// The app went to the background. Only a set-up workspace starts the grace period: during the onboarding there is
    /// no client yet, and locking would clear the keys the setup is sealing with (leaving for longer than the grace
    /// period used to put her setup behind Locked). A setup resumed after a relaunch gets its keys back in `start`.
    func sceneDidLeave() {
        guard session.hasCompletedSetup else { return }
        appLock.sceneDidLeave()
    }

    /// Back in the foreground: locks if she was away longer than the grace period (`AppLockService.sceneDidReturn`).
    func sceneDidReturn() {
        appLock.sceneDidReturn()
    }

    // MARK: - Vault keys

    /// The keys of a setup, at the sign-in and when the app was killed (or reinstalled) during the onboarding (only
    /// `didSignIn` used to install them, so a resumed setup ran with an empty key holder and every sealed write
    /// failed, ENTRY-ACCOUNT-02). A key is created only while the vault holds nothing it could have sealed; otherwise
    /// her own key must come back (iCloud Keychain), or her clients would stay unreadable.
    private func prepareKeysForSetup() async {
        defer { session.claimWorkspace() }
        prepareKeys(createIfMissing: false)
        guard keyManager.status == .needsRestore else { return }
        // D346: an account that already has a key gets it from her other device (K4) or her recovery key, never a new
        // one made here, even while her records have not arrived from iCloud yet.
        if let userID = session.user?.id, await accountHasKey(userID) == true {
            appLock.requireRestore()
        } else if await vaultIsEmpty() {
            prepareKeys(createIfMissing: true)
        } else {
            appLock.requireRestore()
        }
    }

    /// A Keychain that does not answer (the error `try?` used to swallow) leaves her on the Locked screen, whose
    /// Unlock reads the key again, instead of in a setup that cannot save.
    private func prepareKeys(createIfMissing: Bool) {
        do {
            try keyManager.prepare(createIfMissing: createIfMissing)
        } catch {
            appLock.lockNow()
        }
    }

    /// No client is stored yet. A client whose sealed part cannot be read throws, which counts as "not empty".
    private func vaultIsEmpty() async -> Bool {
        guard let repository = vault.repository else { return false }
        return (try? await repository.allClients().isEmpty) ?? false
    }

    // MARK: - Removed from her account (D345)

    /// This iPhone was removed on another of her devices, or its request was refused ("It's not me"). Security
    /// checklist 1: the keys leave memory, the local store closes and its files go, and the session ends. Never an
    /// item deletion (`wipeEverything`), never the synced seed (`deleteSeed`): both would reach her other devices.
    /// `refused` decides what Welcome says once.
    func dropAfterRemoval(refused: Bool, defaults: UserDefaults) {
        keyManager.lock()
        vault.dropLocalCopy()
        defaults.set(refused ? RemovedHereNotice.refused.rawValue : RemovedHereNotice.removed.rawValue,
                     forKey: DefaultsKey.removedHereNotice)
        signOut()
    }

    // MARK: - Sign-out

    /// Leaves her session in the same frame: the keys leave memory (the vault is sealed), her profile is forgotten and
    /// the stage becomes Welcome before this returns. Her last call to the server and the provider's sign-out finish in
    /// the returned task (`SessionService.signOut(farewell:)`); nothing there can show or unseal her data.
    @discardableResult
    func signOut() -> Task<Void, Never> {
        let lastCall = session.user.flatMap { farewell($0.id) }
        keyManager.lock()
        appLock.clearForSignOut()
        profile.clear()
        signInMode = nil
        return session.signOut(farewell: lastCall)
    }
}
