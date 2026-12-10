//
//  RootGate.swift
//  BelloHub
//

/// The one rule that decides which screen is shown: signed out goes to welcome or sign-in, signed in without a setup
/// goes to the onboarding, a set-up workspace is locked or open. The time lock never runs during the onboarding
/// (`RootViewModel.sceneDidLeave`), so a lock there means its keys are missing (restore) or the Keychain did not
/// answer; it still wins over the onboarding, which could not save anything sealed without them. A sign-out clears the
/// lock, so a previous session's lock never hides the next professional's setup (`AppLockService.clearForSignOut`).
/// A workspace that belongs to another Apple ID comes before everything else: nothing of it is opened, shown or
/// overwritten (D-B). An account deleted on another of her devices comes first of all (L3): nothing of it can be
/// opened or synced again, and only "Account deleted on another device" is left to say. Pure, so every combination is
/// tested.
enum RootGate {
    static func stage(
        sessionState: SessionService.State,
        hasCompletedSetup: Bool,
        isLocked: Bool,
        signInMode: SignInMode?,
        workspaceOwnerID: String? = nil,
        deletedElsewhere: Bool = false
    ) -> RootStage {
        switch sessionState {
        case .unknown:
            return .loading
        case .signedOut:
            return signInMode.map(RootStage.signIn) ?? .welcome
        case .signedIn(let user):
            if deletedElsewhere { return .deletedElsewhere }
            if let workspaceOwnerID, workspaceOwnerID != user.id { return .otherWorkspace }
            if isLocked { return .locked }
            return hasCompletedSetup ? .app : .setup
        }
    }

    // MARK: - The lock over the open app

    /// Whether the app is built: open, or locked after it was open in this session, when the Locked screen covers it
    /// in a window of its own (`LockCoverPresenter`) so an open sheet keeps what she typed (WCAG 2.2.5). A cold launch
    /// locks with no app under it.
    static func showsApp(stage: RootStage, appWasOpen: Bool) -> Bool {
        stage == .app || (stage == .locked && appWasOpen)
    }

    /// Whether the app stays built under the lock when the scene goes to the background in `stage`. Locked, it does
    /// not: what the screens under the cover hold (an open record, what she typed) stays in memory only while she is
    /// in front of the Locked screen; once she leaves it, the app is built again after Face ID, like a cold launch
    /// (SEC-2, docs/06 section 4.4).
    static func appWasOpen(leavingWhile stage: RootStage, before: Bool) -> Bool {
        stage == .locked ? false : before
    }

    /// Whether the app counts as open after a move to `stage`: opening it sets it, a lock keeps it, any other stage
    /// (a sign-out, the other workspace) ends it.
    static func appWasOpen(after stage: RootStage, before: Bool) -> Bool {
        switch stage {
        case .app: true
        case .locked: before
        case .loading, .welcome, .signIn, .setup, .otherWorkspace, .deletedElsewhere: false
        }
    }
}
