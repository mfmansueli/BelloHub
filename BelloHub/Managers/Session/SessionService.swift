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
    /// Her account was deleted on another of her devices (the auth backend no longer knows her user, L3): the gate
    /// shows "Account deleted on another device" until she leaves with "Got it" (`RootGate`).
    private(set) var wasDeletedElsewhere = false
    private var expiryPromptDismissedAt: Date?

    private let provider: any AuthProvider
    private let defaults: UserDefaults
    private let now: @Sendable () -> Date
    /// The sign-out still finishing after the app already left her session (`signOut(farewell:)`). A sign-in waits
    /// for it, so the provider's sign-out it ends with can never end the next session.
    @ObservationIgnored private var ending: Task<Void, Never>?

    /// True only inside the farewell of a sign-out: the provider still holds her user there, so her last call to the
    /// server gets its ID token, while every other caller already finds nobody signed in.
    @TaskLocal private static var isFarewell = false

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
        await ending?.value
        let user = await provider.currentUser()
        let ended = [DefaultsKey.deletedAccountUserID, DefaultsKey.endingSessionUserID]
        if let user, ended.contains(where: { defaults.string(forKey: $0) == user.id }) {
            // Her session ended (the account was deleted, or she signed out) but the app stopped before the provider's
            // own sign-out: it still holds her. It ends now instead of opening her workspace again.
            await signOut().value
            return
        }
        defaults.removeObject(forKey: DefaultsKey.endingSessionUserID)
        state = user.map(State.signedIn) ?? .signedOut
        refreshSetupFlag()
    }

    // MARK: - Sign-in

    /// Sends the six-digit code. Throws `AuthError`.
    func requestCode(phoneE164: String) async throws {
        await ending?.value
        try await provider.requestCode(phoneE164: phoneE164)
    }

    /// Checks the code and signs in. Throws `AuthError`.
    func verify(code: String) async throws {
        await ending?.value
        let user = try await provider.verify(code: code)
        clearExpiry()
        state = .signedIn(user)
        refreshSetupFlag()
    }

    /// Signs in with the credential of the native Apple button. Throws `AuthError`.
    func signInWithApple(_ credential: AppleCredential) async throws {
        await ending?.value
        let user = try await provider.signInWithApple(credential)
        clearExpiry()
        state = .signedIn(user)
        refreshSetupFlag()
    }

    /// The ID token the booking server needs, from the provider that holds the user. Throws `ServerError`
    /// (`unauthenticated` when nobody is signed in, `network` when the token could not be refreshed offline). Inside
    /// the farewell of a sign-out it still answers with hers (`signOut(farewell:)`).
    func idToken() async throws -> String {
        guard user != nil || Self.isFarewell else { throw ServerError.unauthenticated }
        do {
            return try await provider.idToken()
        } catch AuthError.network {
            throw ServerError.network
        } catch AuthError.accountDeleted {
            markDeletedElsewhere()
            throw ServerError.unauthenticated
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

    /// The auth backend no longer knows her user: the account was deleted elsewhere. Ignored when nobody is signed in.
    /// It replaces the expiry: signing in again cannot bring a deleted account back.
    func markDeletedElsewhere() {
        guard user != nil else { return }
        isExpired = false
        wasDeletedElsewhere = true
    }

    /// "Not now": the app stays usable on this iPhone; the sign-in comes back with a later refusal.
    func dismissExpiryPrompt() {
        expiryPromptDismissedAt = now()
    }

    #if DEBUG
    /// `-uiDeletedElsewhere`: the development provider never loses its user, so the test ends the account here.
    func deleteElsewhereForUITests() {
        markDeletedElsewhere()
    }

    /// `-uiSessionExpired`: the development provider's session cannot expire, so the test ends it here.
    func expireForUITests() {
        guard user != nil else { return }
        isExpired = true
        expiryPromptDismissedAt = nil
    }
    #endif

    private func clearExpiry() {
        isExpired = false
        wasDeletedElsewhere = false
        expiryPromptDismissedAt = nil
    }

    // MARK: - Sign-out

    /// Ends her session on this iPhone at once: the state is signed out before this returns, so the app leaves her
    /// workspace in the same frame. What still needs her session runs after, in the returned task: `farewell` (her last
    /// call to the server, which still gets her ID token there and nowhere else), then the provider's own sign-out.
    /// Why: the app used to wait for that call before it left, and the owner sat on Account for seconds with nothing
    /// moving (up to the call's 4 s timeout offline, a cold function's start online). The farewell must keep its own
    /// timeout: a sign-in waits for this task. A launch after the app was closed in between finishes it (`restore`).
    @discardableResult
    func signOut(farewell: (@MainActor () async -> Void)? = nil) -> Task<Void, Never> {
        if let userID = user?.id { defaults.set(userID, forKey: DefaultsKey.endingSessionUserID) }
        clearExpiry()
        defaults.removeObject(forKey: DefaultsKey.deletedAccountUserID)
        state = .signedOut
        hasCompletedSetup = false
        let previous = ending
        let task = Task {
            await previous?.value
            if let farewell { await Self.$isFarewell.withValue(true) { await farewell() } }
            try? await provider.signOut()
            defaults.removeObject(forKey: DefaultsKey.endingSessionUserID)
        }
        ending = task
        return task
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
