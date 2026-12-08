//
//  SessionServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("SessionService")
struct SessionServiceTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let name = "test.session.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name) ?? .standard, name)
    }

    @Test("It starts unknown, and restore reads the provider's user")
    func restore() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let user = AuthUser(id: "u1", phoneE164: "+5511987654321")
        let session = SessionService(provider: FakeAuthProvider(user: user), defaults: defaults)
        #expect(session.state == .unknown)

        await session.restore()

        #expect(session.state == .signedIn(user))
        #expect(session.user == user)
    }

    @Test("A launch after a deletion whose session never ended signs the deleted account out")
    func restoreAfterDeletion() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("u1", forKey: DefaultsKey.deletedAccountUserID)
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults)

        await session.restore()

        #expect(session.state == .signedOut)
        #expect(provider.didSignOut)
        #expect(defaults.string(forKey: DefaultsKey.deletedAccountUserID) == nil)
    }

    @Test("Another account than the deleted one is restored as usual")
    func restoreOtherThanDeleted() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("u-old", forKey: DefaultsKey.deletedAccountUserID)
        let user = AuthUser(id: "u1", method: .apple)
        let session = SessionService(provider: FakeAuthProvider(user: user), defaults: defaults)

        await session.restore()

        #expect(session.state == .signedIn(user))
    }

    @Test("A token the server refuses marks the session expired; Not now pauses the prompt; signing in clears it")
    func expiry() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let clock = MutableClock()
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults) { clock.now }
        await session.restore()

        provider.tokenError = .unavailable
        await #expect(throws: ServerError.unauthenticated) { try await session.idToken() }
        #expect(session.isExpired)
        #expect(session.showsExpiryPrompt)

        session.dismissExpiryPrompt()
        session.markExpired()
        #expect(!session.showsExpiryPrompt, "a refusal right after Not now does not bring the sheet back")
        clock.advance(by: SessionService.expiryPromptPause)
        session.markExpired()
        #expect(session.showsExpiryPrompt)

        try await session.signInWithApple(FakeAppleCredentialProvider.sample)
        #expect(!session.isExpired)
        #expect(!session.showsExpiryPrompt)
    }

    @Test("A user the auth backend no longer knows was deleted elsewhere, not expired; signing out clears it (L3)")
    func deletedElsewhere() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()

        provider.tokenError = .accountDeleted
        await #expect(throws: ServerError.unauthenticated) { try await session.idToken() }
        #expect(session.wasDeletedElsewhere)
        #expect(!session.isExpired && !session.showsExpiryPrompt, "signing in again cannot bring it back")

        await session.signOut().value
        #expect(!session.wasDeletedElsewhere)
        session.markDeletedElsewhere()
        #expect(!session.wasDeletedElsewhere, "nobody signed in: nothing was deleted here")
    }

    @Test("Offline is not an expired session, and the development provider never expires")
    func noExpiry() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider(user: AuthUser(id: "u1"))
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()
        provider.tokenError = .network
        _ = try? await session.idToken()
        #expect(!session.isExpired)

        let dev = SessionService(provider: LocalDevAuthProvider(defaults: defaults), defaults: defaults)
        await dev.restore()
        dev.markExpired()
        #expect(!dev.isExpired)
    }

    @Test("Signing in with Apple signs her in without a phone, and a failure leaves her signed out")
    func appleSignIn() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider()
        let session = SessionService(provider: provider, defaults: defaults)

        provider.appleError = .appleFailed
        let sample = FakeAppleCredentialProvider.sample
        await #expect(throws: AuthError.appleFailed) { try await session.signInWithApple(sample) }
        #expect(session.user == nil)

        provider.appleError = nil
        try await session.signInWithApple(sample)
        #expect(session.user?.method == .apple)
        #expect(session.user?.phoneE164 == nil)
        #expect(session.user?.displayName == "Maria Silva")
        #expect(!session.hasCompletedSetup)
    }

    @Test("The development provider signs a fixed Apple user in and remembers it")
    func devApple() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = LocalDevAuthProvider(defaults: defaults)

        let user = try await provider.signInWithApple(.devStub)

        #expect(user.method == .apple)
        #expect(user.displayName == "Helena Duarte")
        #expect(await LocalDevAuthProvider(defaults: defaults).currentUser() == user)
    }

    @Test("With no saved user restore says signed out")
    func restoreSignedOut() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let session = SessionService(provider: FakeAuthProvider(), defaults: defaults)
        await session.restore()
        #expect(session.state == .signedOut)
        #expect(session.user == nil)
        #expect(!session.hasCompletedSetup)
    }

    @Test("A request goes to the provider and its error reaches the caller")
    func requestCode() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider()
        let session = SessionService(provider: provider, defaults: defaults)

        try await session.requestCode(phoneE164: "+5511987654321")
        #expect(provider.requestedPhones == ["+5511987654321"])

        provider.requestError = .tooManyAttempts
        await #expect(throws: AuthError.tooManyAttempts) { try await session.requestCode(phoneE164: "+5511987654321") }
    }

    @Test("A right code signs in, a wrong one leaves her signed out")
    func verify() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider()
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()
        try await session.requestCode(phoneE164: "+5511987654321")

        provider.verifyError = .invalidCode
        await #expect(throws: AuthError.invalidCode) { try await session.verify(code: "000000") }
        #expect(session.state == .signedOut)

        provider.verifyError = nil
        try await session.verify(code: "123456")
        #expect(session.user?.phoneE164 == "+5511987654321")
    }

    @Test("Finishing the setup is remembered for that user only")
    func setupFlagPerUser() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let first = AuthUser(id: "u1", phoneE164: "+5511987654321")
        let session = SessionService(provider: FakeAuthProvider(user: first), defaults: defaults)
        await session.restore()
        #expect(!session.hasCompletedSetup)

        session.completeSetup()
        #expect(session.hasCompletedSetup)

        // A relaunch for the same user still knows it; another user on the same phone does not.
        let relaunched = SessionService(provider: FakeAuthProvider(user: first), defaults: defaults)
        await relaunched.restore()
        #expect(relaunched.hasCompletedSetup)
        let other = SessionService(
            provider: FakeAuthProvider(user: AuthUser(id: "u2", phoneE164: "+351912345678")), defaults: defaults
        )
        await other.restore()
        #expect(!other.hasCompletedSetup)
    }

    @Test("Sign-out clears the user and the setup flag from memory")
    func signOut() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", phoneE164: "+5511987654321"))
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()
        session.completeSetup()

        await session.signOut().value

        #expect(session.state == .signedOut)
        #expect(!session.hasCompletedSetup)
        #expect(provider.didSignOut)
    }

    @Test("Sign-out is signed out at once; only her farewell still gets her token, and the provider ends after it")
    func signOutEndsTheProviderAfterTheFarewell() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()
        let gate = Gate()
        var farewellToken: String?

        let ending = session.signOut {
            farewellToken = try? await session.idToken()
            await gate.wait()
        }

        #expect(session.state == .signedOut)
        #expect(defaults.string(forKey: DefaultsKey.endingSessionUserID) == "u1")
        await #expect(throws: ServerError.unauthenticated) { try await session.idToken() }
        #expect(await Wait.untilMain { gate.hasWaiter })
        #expect(farewellToken == "fake-id-token")
        #expect(!provider.didSignOut)

        gate.open()
        await ending.value
        #expect(provider.didSignOut)
        #expect(defaults.string(forKey: DefaultsKey.endingSessionUserID) == nil)
    }

    @Test("A sign-in waits for the sign-out still finishing, so its provider sign-out never ends the new session")
    func signInWaitsForTheEndingSession() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults)
        await session.restore()
        let gate = Gate()
        session.signOut { await gate.wait() }
        #expect(await Wait.untilMain { gate.hasWaiter })

        let signIn = Task { try await session.signInWithApple(AppleCredential.devStub) }
        // Room for the sign-in to run (yields, not a delay): it is held behind the farewell, the provider not asked.
        for _ in 0..<10 { await Task.yield() }
        #expect(provider.appleCredentials.isEmpty, "the sign-in did not wait for the sign-out")
        #expect(session.state == .signedOut)

        gate.open()
        try await signIn.value
        #expect(session.user?.id == "fake-apple-user")
        #expect(await provider.currentUser()?.id == "fake-apple-user", "the old sign-out ended the new session")
    }

    @Test("A launch after a sign-out the app was closed during ends the provider's session instead of opening hers")
    func restoreFinishesAnInterruptedSignOut() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("u1", forKey: DefaultsKey.endingSessionUserID)
        let provider = FakeAuthProvider(user: AuthUser(id: "u1", method: .apple))
        let session = SessionService(provider: provider, defaults: defaults)

        await session.restore()

        #expect(session.state == .signedOut)
        #expect(provider.didSignOut)
        #expect(defaults.string(forKey: DefaultsKey.endingSessionUserID) == nil)
    }

    @Test("Completing the setup while signed out does nothing")
    func completeWhileSignedOut() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let session = SessionService(provider: FakeAuthProvider(), defaults: defaults)
        await session.restore()
        session.completeSetup()
        #expect(!session.hasCompletedSetup)
        #expect(defaults.string(forKey: DefaultsKey.setupCompletedUserID) == nil)
    }
}

@Suite("LocalDevAuthProvider")
struct LocalDevAuthProviderTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let name = "test.localdev.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name) ?? .standard, name)
    }

    @Test("Only the fixed code signs in, and the user survives a relaunch")
    func signIn() async throws {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = LocalDevAuthProvider(defaults: defaults)
        #expect(await provider.currentUser() == nil)

        try await provider.requestCode(phoneE164: "+5511987654321")
        await #expect(throws: AuthError.invalidCode) { try await provider.verify(code: "654321") }
        let user = try await provider.verify(code: LocalDevAuthProvider.fixedCode)

        #expect(user.phoneE164 == "+5511987654321")
        #expect(await LocalDevAuthProvider(defaults: defaults).currentUser() == user)
        try await provider.signOut()
        #expect(await LocalDevAuthProvider(defaults: defaults).currentUser() == nil)
    }

    @Test("A code with no request first, or a bad number, is refused")
    func refusals() async {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let provider = LocalDevAuthProvider(defaults: defaults)
        await #expect(throws: AuthError.invalidCode) { try await provider.verify(code: LocalDevAuthProvider.fixedCode) }
        await #expect(throws: AuthError.invalidPhone) { try await provider.requestCode(phoneE164: "123") }
    }

    @Test("The phone path is offered only by a provider that can send codes; the Firebase provider cannot in v1")
    @MainActor
    func phoneSignInCapability() {
        let (defaults, name) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(!SessionService(provider: FirebaseAuthProvider(), defaults: defaults).supportsPhoneSignIn)
        let development = SessionService(provider: LocalDevAuthProvider(defaults: defaults), defaults: defaults)
        #expect(development.supportsPhoneSignIn)
    }
}
