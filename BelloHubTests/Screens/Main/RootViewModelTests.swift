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
    private func makeRig(userID: String? = "pro-a", seed: Data? = Self.seed) -> Rig {
        let suite = "test.root.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let store = InMemoryKeyStore(seed: seed)
        let keys = KeyManager(store: store)
        let lock = AppLockService(keyManager: keys, biometrics: FakeBiometrics([.success]), defaults: defaults)
        let session = SessionService(
            provider: FakeAuthProvider(user: userID.map { AuthUser(id: $0, method: .apple) }), defaults: defaults
        )
        let repository = InMemoryClientRecordRepository()
        let vault = VaultService(repository: repository)
        let model = RootViewModel(
            session: session, appLock: lock, keyManager: keys, profile: ProfileService(vault: vault), vault: vault
        )
        return Rig(
            model: model, session: session, keys: keys, store: store, lock: lock, repository: repository,
            defaults: defaults, suite: suite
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
        _ = await rig.repository.save(makeClient())

        await rig.model.start()

        #expect(rig.model.stage == .locked)
        #expect(rig.lock.failure == .keyMissing)
        #expect(try rig.store.loadSeed() == nil)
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
    }
}
