//
//  RootViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("RootViewModel")
struct RootViewModelTests {
    private struct Rig {
        let model: RootViewModel
        let session: SessionService
        let provider: FakeAuthProvider
        let keys: KeyManager
        let store: InMemoryKeyStore
        let lock: AppLockService
        let repository: InMemoryClientRecordRepository
        let defaults: UserDefaults
        let suite: String

        func cleanUp() { defaults.removePersistentDomain(forName: suite) }
    }

    private static let seed = Data(repeating: 7, count: 16)

    /// A phone whose saved session is `userID`. The key store is **not** read before `start()`: nothing is installed
    /// in memory, as after a cold launch.
    private func makeRig(
        userID: String? = "pro-a", seed: Data? = Self.seed, keyCheck: FakeVaultKeyCheck? = nil,
        farewell: @escaping @MainActor (String) -> (@MainActor () async -> Void)? = { _ in nil }
    ) -> Rig {
        let suite = "test.root.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let store = InMemoryKeyStore(seed: seed)
        let keys = KeyManager(store: store)
        let lock = AppLockService(
            keyManager: keys, keyCheck: keyCheck, biometrics: FakeBiometrics([.success]), defaults: defaults
        )
        let provider = FakeAuthProvider(user: userID.map { AuthUser(id: $0, method: .apple) })
        let session = SessionService(provider: provider, defaults: defaults)
        let repository = InMemoryClientRecordRepository()
        let vault = VaultService(repository: repository)
        let model = RootViewModel(
            session: session, appLock: lock, keyManager: keys, profile: ProfileService(vault: vault), vault: vault,
            farewell: farewell
        )
        return Rig(
            model: model, session: session, provider: provider, keys: keys, store: store, lock: lock,
            repository: repository, defaults: defaults, suite: suite
        )
    }

    // MARK: - Resumed setup (ENTRY-ACCOUNT-02)

    @Test("A setup resumed after a relaunch installs the vault keys from the store")
    func resumedSetupInstallsKeys() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }

        await rig.model.start()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        _ = try rig.keys.inboxPrivateKey()
    }

    @Test("A resumed setup on a phone that lost its key, with nothing saved yet, starts a new key")
    func resumedSetupWithoutKeyOrData() async throws {
        let rig = makeRig(seed: nil)
        defer { rig.cleanUp() }

        await rig.model.start()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        #expect(try rig.store.loadSeed() != nil)
    }

    @Test("A resumed setup that lost its key while clients exist asks for the words instead of a new key")
    func resumedSetupWithDataNeedsRestore() async throws {
        let rig = makeRig(seed: nil)
        defer { rig.cleanUp() }
        _ = try await rig.repository.save(makeClient())

        await rig.model.start()

        #expect(rig.model.stage == .locked)
        #expect(rig.lock.failure == .keyMissing)
        #expect(try rig.store.loadSeed() == nil)
    }

    // MARK: - Her second iPhone (D201, owner's iPhone 15 Pro, 2026-12-07)

    @Test("A first sign-in on her second iPhone, with her records already here from iCloud, waits for her key")
    func secondIPhoneWaitsForHerKey() async throws {
        let rig = makeRig(seed: nil)
        defer { rig.cleanUp() }
        _ = try await rig.repository.save(makeClient())
        await rig.session.restore()

        await rig.model.didSignIn()

        #expect(rig.model.stage == .locked)
        #expect(rig.lock.failure == .keyMissing)
        #expect(try rig.store.loadSeed() == nil, "no key of its own, which would open none of her records")
    }

    @Test("A first sign-in on a new iPhone with nothing in the vault still makes her key")
    func firstIPhoneMakesTheKey() async throws {
        let rig = makeRig(seed: nil)
        defer { rig.cleanUp() }
        await rig.session.restore()

        await rig.model.didSignIn()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        #expect(try rig.store.loadSeed() != nil)
    }

    @Test("Opening the records that arrived from iCloud with a key that opens none of them goes to Locked, not in")
    func openWorkspaceWithAnotherKey() async {
        let rig = makeRig(keyCheck: FakeVaultKeyCheck(opens: false))
        defer { rig.cleanUp() }
        await rig.model.start()
        #expect(rig.model.stage == .setup)

        await rig.model.didFinishSetup()

        #expect(rig.model.stage == .locked)
        #expect(rig.lock.failure == .keyMismatch)
        #expect(rig.keys.status == .locked)
    }

    // MARK: - Lock during the setup

    @Test("Leaving the app during the setup never locks it: no client exists yet and its keys stay")
    func noLockDuringSetup() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }
        rig.defaults.set(0, forKey: DefaultsKey.lockGraceSeconds)
        await rig.model.start()
        #expect(rig.model.stage == .setup)

        rig.model.sceneDidLeave()
        rig.model.sceneDidReturn()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        _ = try rig.keys.inboxPrivateKey()
    }

    @Test("Once the setup is done, leaving for longer than the grace period locks as usual")
    func lockAfterSetup() async {
        let rig = makeRig()
        defer { rig.cleanUp() }
        rig.defaults.set(0, forKey: DefaultsKey.lockGraceSeconds)
        await rig.model.start()
        await rig.model.didFinishSetup()
        #expect(rig.model.stage == .app)

        rig.model.sceneDidLeave()
        rig.model.sceneDidReturn()

        #expect(rig.model.stage == .locked)
        #expect(rig.keys.status == .locked)
    }

    // MARK: - Way out of Locked (ENTRY-ACCOUNT-08)

    @Test("Signing out from Locked keeps the records and the key, and the same Apple ID gets back in")
    func signOutFromLockedKeepsData() async throws {
        let rig = makeRig(userID: "fake-apple-user")
        defer { rig.cleanUp() }
        rig.defaults.set("fake-apple-user", forKey: DefaultsKey.setupCompletedUserID)
        _ = try await rig.repository.save(makeClient())
        await rig.model.start()
        #expect(rig.model.stage == .locked)

        await rig.model.signOut().value

        #expect(rig.model.stage == .welcome)
        #expect(await rig.repository.allClients().count == 1)
        #expect(try rig.store.loadSeed() == Self.seed)
        try await rig.session.signInWithApple(AppleCredential.devStub)
        await rig.model.didSignIn()
        #expect(rig.model.stage == .app)
    }

    @Test("A lock left by the previous session never hides the next professional's setup")
    func signOutFromLockedThenNewSetup() async throws {
        let rig = makeRig(userID: "fake-apple-user")
        defer { rig.cleanUp() }
        rig.defaults.set("fake-apple-user", forKey: DefaultsKey.setupCompletedUserID)
        await rig.model.start()
        #expect(rig.model.stage == .locked)
        await rig.model.signOut().value
        rig.defaults.removeObject(forKey: DefaultsKey.setupCompletedUserID)
        rig.defaults.removeObject(forKey: DefaultsKey.workspaceOwnerUserID)
        rig.session.reloadWorkspaceFlags()

        try await rig.session.signInWithApple(AppleCredential.devStub)
        await rig.model.didSignIn()

        #expect(rig.model.stage == .setup)
    }

    @Test("Sign-out reads her id for the push unregister while her session still exists")
    func signOutPreparesTheFarewellFirst() async {
        var seen: [(String, Bool)] = []
        var session: SessionService?
        let rig = makeRig(userID: "pro-a") { id in
            seen.append((id, session?.user != nil))
            return nil
        }
        session = rig.session
        defer { rig.cleanUp() }
        await rig.model.start()

        await rig.model.signOut().value

        #expect(seen.map(\.0) == ["pro-a"])
        #expect(seen.first?.1 == true, "still signed in when the push token is read")
    }

    @Test("Sign-out leaves at once: Welcome and the sealed vault first, her last server call and the provider after")
    func signOutFlipsTheStageBeforeTheFarewell() async throws {
        let gate = Gate()
        var tokenInFarewell: String?
        var session: SessionService?
        let rig = makeRig(userID: "fake-apple-user") { _ in
            return {
                // Her last call still gets her token, although the app already shows Welcome.
                tokenInFarewell = try? await session?.idToken()
                await gate.wait()
            }
        }
        session = rig.session
        defer { rig.cleanUp() }
        rig.defaults.set("fake-apple-user", forKey: DefaultsKey.setupCompletedUserID)
        await rig.model.start()
        await rig.lock.unlock()
        #expect(rig.model.stage == .app)
        #expect(rig.keys.status == .unlocked)

        let ending = rig.model.signOut()

        // In the same turn of the main actor: nothing waited on the server.
        #expect(rig.model.stage == .welcome)
        #expect(rig.keys.status == .locked, "the vault keys are still in memory")
        await #expect(throws: ServerError.unauthenticated) { try await rig.session.idToken() }
        #expect(await Wait.untilMain { gate.hasWaiter })
        #expect(tokenInFarewell == "fake-id-token")
        #expect(!rig.provider.didSignOut, "the provider ended before her last call")

        gate.open()
        await ending.value

        #expect(rig.provider.didSignOut)
        #expect(rig.defaults.string(forKey: DefaultsKey.endingSessionUserID) == nil)
        #expect(rig.model.stage == .welcome)
    }

    // MARK: - Another Apple ID (ENTRY-ACCOUNT-03, D-B)

    @Test("Another Apple ID on a phone that holds a workspace is stopped, with no key read and the owner kept")
    func otherAppleIDIsBlocked() async throws {
        let rig = makeRig(userID: nil)
        defer { rig.cleanUp() }
        rig.defaults.set("pro-a", forKey: DefaultsKey.setupCompletedUserID)
        await rig.model.start()

        try await rig.session.signInWithApple(AppleCredential.devStub)
        await rig.model.didSignIn()

        #expect(rig.model.stage == .otherWorkspace)
        #expect(rig.keys.status == .unknown)
        #expect(rig.session.workspaceOwnerID == "pro-a")
    }

    @Test("A cold launch of another Apple ID's session stays on the blocking screen")
    func otherAppleIDOnLaunch() async {
        let rig = makeRig(userID: "pro-b")
        defer { rig.cleanUp() }
        rig.defaults.set("pro-a", forKey: DefaultsKey.workspaceOwnerUserID)

        await rig.model.start()

        #expect(rig.model.stage == .otherWorkspace)
        #expect(rig.keys.status == .unknown)
    }

    @Test("After the other workspace is erased she starts her own setup with a key and owns the phone")
    func afterErase() async {
        let rig = makeRig(userID: "pro-b")
        defer { rig.cleanUp() }
        rig.defaults.set("pro-a", forKey: DefaultsKey.workspaceOwnerUserID)
        await rig.model.start()
        rig.defaults.removeObject(forKey: DefaultsKey.workspaceOwnerUserID)

        await rig.model.didEraseOtherWorkspace()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        #expect(rig.session.workspaceOwnerID == "pro-b")
    }

    @Test("The owner signing back in opens her own workspace")
    func ownerSignsBackIn() async throws {
        let rig = makeRig(userID: nil)
        defer { rig.cleanUp() }
        rig.defaults.set("fake-apple-user", forKey: DefaultsKey.setupCompletedUserID)
        await rig.model.start()

        try await rig.session.signInWithApple(AppleCredential.devStub)
        await rig.model.didSignIn()

        #expect(rig.model.stage == .app)
    }

    @Test("A first sign-in creates the key before the onboarding")
    func firstSignInCreatesKey() async throws {
        let rig = makeRig(userID: nil, seed: nil)
        defer { rig.cleanUp() }
        await rig.model.start()
        #expect(rig.model.stage == .welcome)

        try await rig.session.signInWithApple(AppleCredential.devStub)
        await rig.model.didSignIn()

        #expect(rig.model.stage == .setup)
        #expect(rig.keys.status == .unlocked)
        #expect(rig.session.workspaceOwnerID == "fake-apple-user")
    }

    // MARK: - Setup notice (E11)

    @Test("E11: a booking-page part that did not save is said once on arrival, never again")
    func bookingSetupNoticeOnce() {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        #expect(!rig.model.takeBookingSetupNotice())

        rig.model.noteBookingSetupNotSaved()
        #expect(rig.model.takeBookingSetupNotice())
        #expect(!rig.model.takeBookingSetupNotice())
    }
}
