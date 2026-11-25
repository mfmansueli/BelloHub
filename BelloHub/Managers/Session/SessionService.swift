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
    /// The server ended the session (a token it refused, or one the provider could not refresh): bookings and the page
    /// cannot sync until she signs in again. The vault is untouched (ENTRY-ACCOUNT-10).
    private(set) var isExpired = false
    private var expiryPromptDismissedAt: Date?

    private let provider: any AuthProvider
    private let defaults: UserDefaults
    private let now: @Sendable () -> Date

    /// After "Not now", the sign-in is offered again only when a refusal comes this long after.
    static let expiryPromptPause: TimeInterval = 15 * 60

    /// Whether the phone code is a way in on this build (the Welcome screen hides it otherwise).
    var supportsPhoneSignIn: Bool { provider.supportsPhoneSignIn }

    init(
        provider: any AuthProvider = AuthProviderFactory.make(),
        defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.provider = provider
        self.defaults = defaults
        self.now = now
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
        clearExpiry()
        state = .signedIn(user)
        refreshSetupFlag()
    }

    /// Signs in with the credential of the native Apple button. Throws `AuthError`.
    func signInWithApple(_ credential: AppleCredential) async throws {
        let user = try await provider.signInWithApple(credential)
        clearExpiry()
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
            markExpired()
            throw ServerError.unauthenticated
        }
    }

    // MARK: - Expired session

    /// Whether the "Sign in again" sheet is up: expired, and not put off with "Not now" since the last refusal.
    var showsExpiryPrompt: Bool { isExpired && expiryPromptDismissedAt == nil }

    /// The server refused her token. Ignored when nobody is signed in or the provider's session cannot expire.
    func markExpired() {
        guard user != nil, provider.sessionCanExpire else { return }
        isExpired = true
        if let dismissed = expiryPromptDismissedAt, now().timeIntervalSince(dismissed) >= Self.expiryPromptPause {
            expiryPromptDismissedAt = nil
        }
    }

    /// "Not now": the app stays usable on this iPhone; the sign-in comes back with a later refusal.
    func dismissExpiryPrompt() {
        expiryPromptDismissedAt = now()
    }

    #if DEBUG
    /// `-uiSessionExpired`: the development provider's session cannot expire, so the test ends it here.
    func expireForUITests() {
        guard user != nil else { return }
        isExpired = true
        expiryPromptDismissedAt = nil
    }
    #endif

    private func clearExpiry() {
        isExpired = false
        expiryPromptDismissedAt = nil
    }

    func signOut() async {
        try? await provider.signOut()
        clearExpiry()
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
