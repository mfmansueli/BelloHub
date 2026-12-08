//
//  RootGateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("RootGate")
struct RootGateTests {
    private let user = AuthUser(id: "u1", phoneE164: "+5511987654321")

    private func stage(
        _ state: SessionService.State, setup: Bool = false, locked: Bool = false, mode: SignInMode? = nil,
        owner: String? = nil, deletedElsewhere: Bool = false
    ) -> RootStage {
        RootGate.stage(
            sessionState: state, hasCompletedSetup: setup, isLocked: locked, signInMode: mode, workspaceOwnerID: owner,
            deletedElsewhere: deletedElsewhere
        )
    }

    @Test("An account deleted on another device comes before the lock, the setup and another workspace (L3)")
    func deletedElsewhere() {
        #expect(stage(.signedIn(user), setup: true, deletedElsewhere: true) == .deletedElsewhere)
        #expect(stage(.signedIn(user), setup: true, locked: true, deletedElsewhere: true) == .deletedElsewhere)
        #expect(stage(.signedIn(user), deletedElsewhere: true) == .deletedElsewhere)
        #expect(stage(.signedIn(user), owner: "u2", deletedElsewhere: true) == .deletedElsewhere)
        #expect(stage(.signedOut, deletedElsewhere: true) == .welcome, "signed out: the start, as always")
        #expect(!RootStage.deletedElsewhere.isSignedOut)
    }

    @Test("Before the saved session is read the app is loading")
    func loading() {
        #expect(stage(.unknown, setup: true, locked: true) == .loading)
    }

    @Test("Signed out shows the welcome, or the sign-in she chose")
    func signedOut() {
        #expect(stage(.signedOut) == .welcome)
        #expect(stage(.signedOut, mode: .create) == .signIn(.create))
        #expect(stage(.signedOut, mode: .existing) == .signIn(.existing))
    }

    @Test("Signed in without a finished setup goes to the onboarding, and to Locked only while its keys are missing")
    func setup() {
        #expect(stage(.signedIn(user)) == .setup)
        #expect(stage(.signedIn(user), locked: true) == .locked)
    }

    @Test("A set-up workspace is locked or open")
    func lockedOrApp() {
        #expect(stage(.signedIn(user), setup: true, locked: true) == .locked)
        #expect(stage(.signedIn(user), setup: true, locked: false) == .app)
    }

    @Test("Another Apple ID on a phone that holds a workspace is stopped before the setup, the lock or the app")
    func otherWorkspace() {
        #expect(stage(.signedIn(user), owner: "u2") == .otherWorkspace)
        #expect(stage(.signedIn(user), locked: true, owner: "u2") == .otherWorkspace)
        #expect(stage(.signedIn(user), setup: true, owner: "u2") == .otherWorkspace)
        #expect(stage(.signedIn(user), setup: true, owner: "u1") == .app)
        #expect(stage(.signedOut, owner: "u2") == .welcome)
    }

    @Test("A sign-in choice never overrides a signed-in session")
    func signedInIgnoresChoice() {
        #expect(stage(.signedIn(user), setup: true, mode: .create) == .app)
    }

    @Test("A lock while the app is open keeps the app under the Locked screen; a cold launch has none to keep")
    func lockKeepsTheOpenApp() {
        #expect(RootGate.showsApp(stage: .app, appWasOpen: false))
        #expect(RootGate.showsApp(stage: .locked, appWasOpen: true))
        #expect(!RootGate.showsApp(stage: .locked, appWasOpen: false))
        #expect(!RootGate.showsApp(stage: .welcome, appWasOpen: true))
    }

    @Test("Leaving the app while it is locked lets the app under the cover go; leaving it open keeps it")
    func leavingTheLockLetsTheAppGo() {
        #expect(!RootGate.appWasOpen(leavingWhile: .locked, before: true))
        #expect(RootGate.appWasOpen(leavingWhile: .app, before: true))
        #expect(!RootGate.appWasOpen(leavingWhile: .app, before: false))
        // Back from the background still locked: a plain Locked stage, the app built again after Face ID.
        let open = RootGate.appWasOpen(leavingWhile: .locked, before: true)
        #expect(!RootGate.showsApp(stage: .locked, appWasOpen: open))
        #expect(RootGate.showsApp(stage: .app, appWasOpen: RootGate.appWasOpen(after: .app, before: open)))
    }

    @Test("The app counts as open from its first showing until a stage other than the lock")
    func appWasOpenFollowsTheStages() {
        // Cold launch: locked first, nothing open yet.
        var open = RootGate.appWasOpen(after: .locked, before: false)
        #expect(!open)
        open = RootGate.appWasOpen(after: .app, before: open)
        #expect(open)
        // The time lock or Lock now keeps it.
        open = RootGate.appWasOpen(after: .locked, before: open)
        #expect(open)
        // Signing out from the Locked screen ends it, so the next session's lock is a plain Locked stage.
        for stage in [RootStage.welcome, .signIn(.existing), .setup, .otherWorkspace, .deletedElsewhere, .loading] {
            #expect(!RootGate.appWasOpen(after: stage, before: true))
        }
    }
}
