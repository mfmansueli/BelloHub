//
//  SessionService.swift
//  BelloHub
//

import Foundation
import Observation

/// Owns the current professional. Nothing else reads the auth SDK (CLAUDE.md section 2). Created once at the root of
/// the app session and read through the environment.
@MainActor
@Observable
final class SessionService {
    enum State: Equatable {
        /// Not looked at yet (the first instant of a launch).
        case unknown
        case signedOut
        case signedIn(AuthUser)
    }

    private(set) var state: State = .unknown
    /// Whether the workspace setup finished for the signed-in user on this phone.
    private(set) var hasCompletedSetup = false
    /// Whose workspace this iPhone holds, whoever is signed in (`DefaultsKey.workspaceOwnerUserID`). Nil on a phone
    /// with no workspace yet.
    private(set) var workspaceOwnerID: String?

    private let provider: any AuthProvider
    private let defaults: UserDefaults

    /// Whether the phone code is a way in on this build (the Welcome screen hides it otherwise).
    var supportsPhoneSignIn: Bool { provider.supportsPhoneSignIn }

    init(provider: any AuthProvider = AuthProviderFactory.make(), defaults: UserDefaults = .standard) {
        self.provider = provider
        self.defaults = defaults
    }

    var user: AuthUser? {
        if case .signedIn(let user) = state { user } else { nil }
    }

    // MARK: - Lifecycle

    /// Reads the user the provider kept from the last launch. Call once, when the app starts.
    func restore() async {
        let user = await provider.currentUser()
        if let user, defaults.string(forKey: DefaultsKey.deletedAccountUserID) == user.id {
            // The account was deleted but the app stopped before the session ended: the provider still holds it.
            await signOut()
            return
        }
        state = user.map(State.signedIn) ?? .signedOut
        refreshSetupFlag()
    }

    // MARK: - Sign-in

    /// Sends the six-digit code. Throws `AuthError`.
    func requestCode(phoneE164: String) async throws {
        try await provider.requestCode(phoneE164: phoneE164)
    }

    /// Checks the code and signs in. Throws `AuthError`.
    func verify(code: String) async throws {
        let user = try await provider.verify(code: code)
        state = .signedIn(user)
        refreshSetupFlag()
    }

    /// Signs in with the credential of the native Apple button. Throws `AuthError`.
    func signInWithApple(_ credential: AppleCredential) async throws {
        let user = try await provider.signInWithApple(credential)
        state = .signedIn(user)
        refreshSetupFlag()
    }

    /// The ID token the booking server needs, from the provider that holds the user. Throws `ServerError`
    /// (`unauthenticated` when nobody is signed in, `network` when the token could not be refreshed offline).
    func idToken() async throws -> String {
        guard user != nil else { throw ServerError.unauthenticated }
        do {
            return try await provider.idToken()
        } catch AuthError.network {
            throw ServerError.network
        } catch {
            throw ServerError.unauthenticated
        }
    }

    func signOut() async {
        try? await provider.signOut()
        defaults.removeObject(forKey: DefaultsKey.deletedAccountUserID)
        state = .signedOut
        hasCompletedSetup = false
    }

    // MARK: - Setup

    /// Records that the setup finished for this user, so a relaunch goes to the lock screen and not to onboarding.
    func completeSetup() {
        guard let user else { return }
        defaults.set(user.id, forKey: DefaultsKey.setupCompletedUserID)
        claimWorkspace()
        hasCompletedSetup = true
    }

    /// The signed-in user becomes the owner of this iPhone's workspace, unless another one already is.
    func claimWorkspace() {
        guard let user, workspaceOwnerID == nil else { return }
        defaults.set(user.id, forKey: DefaultsKey.workspaceOwnerUserID)
        workspaceOwnerID = user.id
    }

    /// Reads the setup and owner flags again, after the workspace on this iPhone was erased.
    func reloadWorkspaceFlags() {
        refreshSetupFlag()
    }

    private func refreshSetupFlag() {
        workspaceOwnerID = defaults.string(forKey: DefaultsKey.workspaceOwnerUserID)
            ?? defaults.string(forKey: DefaultsKey.setupCompletedUserID)
        guard let user else {
            hasCompletedSetup = false
            return
        }
        hasCompletedSetup = defaults.string(forKey: DefaultsKey.setupCompletedUserID) == user.id
    }
}
