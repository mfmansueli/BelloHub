//
//  AppLockServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("AppLockService")
struct AppLockServiceTests {
    private struct Rig {
        let lock: AppLockService
        let keys: KeyManager
        let biometrics: FakeBiometrics
        let clock: MutableClock
        let defaults: UserDefaults
        let suite: String
    }

    private func makeRig(
        _ results: [BiometricResult] = [.success], seed: Data? = Data(repeating: 9, count: 16),
        keyCheck: FakeVaultKeyCheck? = nil
    ) -> Rig {
        let suite = "test.lock.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let keys = KeyManager(store: InMemoryKeyStore(seed: seed))
        let biometrics = FakeBiometrics(results)
        let clock = MutableClock()
        let lock = AppLockService(keyManager: keys, keyCheck: keyCheck, biometrics: biometrics, defaults: defaults) {
            clock.now
        }
        return Rig(lock: lock, keys: keys, biometrics: biometrics, clock: clock, defaults: defaults, suite: suite)
    }

    @Test("A cold launch of a set-up workspace is locked and has no keys in memory")
    func coldLaunch() async throws {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        try rig.keys.prepare(createIfMissing: false)
        #expect(rig.keys.status == .unlocked)

        await rig.lock.prepareForLaunch()

        #expect(rig.lock.isLocked)
        #expect(rig.keys.status == .locked)
    }

    @Test("A cold launch with the lock turned off opens straight away")
    func coldLaunchDisabled() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        rig.defaults.set(false, forKey: DefaultsKey.lockEnabled)

        await rig.lock.prepareForLaunch()

        #expect(!rig.lock.isLocked)
        #expect(rig.keys.status == .unlocked)
        #expect(rig.biometrics.calls == 0)
    }

    @Test("Face ID success opens the vault")
    func unlockSuccess() async {
        let rig = makeRig([.success])
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()

        await rig.lock.unlock()

        #expect(!rig.lock.isLocked)
        #expect(rig.keys.status == .unlocked)
        #expect(rig.lock.failure == nil)
    }

    @Test("A face that does not match stays locked and says so; cancelling says nothing")
    func unlockFailure() async {
        let rig = makeRig([.failed, .cancelled, .success])
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()

        await rig.lock.unlock()
        #expect(rig.lock.isLocked)
        #expect(rig.lock.failure == .notRecognized)

        await rig.lock.unlock()
        #expect(rig.lock.isLocked)

        await rig.lock.unlock()
        #expect(!rig.lock.isLocked)
        #expect(rig.lock.failure == nil)
        #expect(rig.biometrics.calls == 3)
    }

    @Test("A phone with no passcode cannot ask, so the vault opens")
    func unavailable() async {
        let rig = makeRig([.unavailable])
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(!rig.lock.isLocked)
    }

    @Test("A phone with no key for her records says so and stays locked")
    func keyMissing() async {
        let rig = makeRig([.success], seed: nil)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()

        await rig.lock.unlock()

        #expect(rig.lock.isLocked)
        #expect(rig.lock.failure == .keyMissing)
        #expect(rig.keys.status == .needsRestore)
    }

    @Test("Returning after the grace period locks; returning sooner does not")
    func grace() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        rig.defaults.set(60, forKey: DefaultsKey.lockGraceSeconds)
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(!rig.lock.isLocked)

        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 59)
        rig.lock.sceneDidReturn()
        #expect(!rig.lock.isLocked)

        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 61)
        rig.lock.sceneDidReturn()
        #expect(rig.lock.isLocked)
        #expect(rig.keys.status == .locked)
    }

    @Test("The default grace is five minutes, a stored choice is kept, and a bad stored value is ignored")
    func graceSetting() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        #expect(rig.lock.graceSeconds == 300)
        rig.defaults.set(60, forKey: DefaultsKey.lockGraceSeconds)
        #expect(rig.lock.graceSeconds == 60, "the minute she chose before the default changed stays")
        rig.defaults.set(0, forKey: DefaultsKey.lockGraceSeconds)
        #expect(rig.lock.graceSeconds == 0)
        rig.defaults.set(7, forKey: DefaultsKey.lockGraceSeconds)
        #expect(rig.lock.graceSeconds == 300)
    }

    @Test("Away four minutes with the default grace stays open; past five minutes it locks")
    func defaultGraceIsFiveMinutes() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()

        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 240)
        rig.lock.sceneDidReturn()
        #expect(!rig.lock.isLocked)

        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 301)
        rig.lock.sceneDidReturn()
        #expect(rig.lock.isLocked)
    }

    @Test("Lock now locks at once, and signing in with a code opens without a face")
    func lockNowAndSignIn() async throws {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        try rig.keys.prepare(createIfMissing: false)

        rig.lock.lockNow()
        #expect(rig.lock.isLocked)

        await rig.lock.openAfterSignIn()
        #expect(!rig.lock.isLocked)
        #expect(rig.biometrics.calls == 0)
    }

    @Test("Leaving while already locked changes nothing")
    func leaveWhileLocked() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 9_999)
        rig.lock.sceneDidReturn()
        #expect(rig.lock.isLocked)
    }

    @Test("The Face ID sheet turns the scene inactive and active without a background: the app stays open")
    func sheetWithoutBackground() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(!rig.lock.isLocked)

        // The system sheet closes and the scene becomes active again, long after launch, with no background seen.
        rig.clock.advance(by: 3_600)
        rig.lock.sceneDidReturn()
        #expect(!rig.lock.isLocked)
    }

    @Test("An old trip to the background cannot lock the app again after she unlocked it")
    func staleLeaveIsForgotten() async {
        let rig = makeRig()
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        rig.defaults.set(60, forKey: DefaultsKey.lockGraceSeconds)
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()

        rig.lock.sceneDidLeave()
        rig.clock.advance(by: 120)
        rig.lock.sceneDidReturn()
        #expect(rig.lock.isLocked)

        // She unlocks; the sheet closing makes the scene active once more, and the old leave must not count again.
        await rig.lock.unlock()
        #expect(!rig.lock.isLocked)
        rig.clock.advance(by: 120)
        rig.lock.sceneDidReturn()
        #expect(!rig.lock.isLocked)
    }

    // MARK: - A key that is not hers

    @Test("Face ID passes but the key opens none of her records: Locked stays, says why, and the key leaves memory")
    func wrongKeyKeepsLocked() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()

        await rig.lock.unlock()

        #expect(rig.lock.isLocked)
        #expect(rig.lock.failure == .keyMismatch)
        #expect(rig.lock.failure?.needsKey == true, "the 12 words are offered, as for a missing key")
        #expect(rig.keys.status == .locked)
        #expect(check.checks == 1)
    }

    @Test("Once the right key is on the iPhone, Unlock opens the app")
    func rightKeyArrives() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(rig.lock.failure == .keyMismatch)

        check.opens = true
        await rig.lock.unlock()

        #expect(!rig.lock.isLocked)
        #expect(rig.lock.failure == nil)
        #expect(rig.keys.status == .unlocked)
    }

    @Test("With the lock off, a key that opens none of her records never shows the app")
    func wrongKeyWithLockOff() async {
        let rig = makeRig(keyCheck: FakeVaultKeyCheck(opens: false))
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        rig.defaults.set(false, forKey: DefaultsKey.lockEnabled)

        await rig.lock.prepareForLaunch()

        #expect(rig.lock.isLocked)
        #expect(rig.lock.failure == .keyMismatch)
        #expect(rig.biometrics.calls == 0)
    }

    @Test("Signing in again with a key that opens none of her records goes to Locked, not into the app")
    func wrongKeyAfterSignIn() async {
        let rig = makeRig(keyCheck: FakeVaultKeyCheck(opens: false))
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }

        await rig.lock.openAfterSignIn()

        #expect(rig.lock.isLocked)
        #expect(rig.lock.failure == .keyMismatch)
    }

    @Test("A key that opens her records opens the app as before, after one check")
    func rightKeyOpens() async {
        let check = FakeVaultKeyCheck(opens: true)
        let rig = makeRig([.success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()

        await rig.lock.unlock()

        #expect(!rig.lock.isLocked)
        #expect(rig.lock.failure == nil)
        #expect(check.checks == 1)
    }

    @Test("Continue without them: after Face ID the app opens with this key, and the key is remembered as hers")
    func continueWithThisKey() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(rig.lock.failure == .keyMismatch)

        await rig.lock.openKeepingSealedRecords()

        #expect(!rig.lock.isLocked)
        #expect(rig.lock.failure == nil)
        #expect(check.accepted == 1)
        #expect(rig.biometrics.calls == 2, "the face is asked again: the Locked screen may have waited")
    }

    @Test("Continue without them never opens without her face, and is not offered for other failures")
    func continueNeedsHerFace() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .failed], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.openKeepingSealedRecords()
        #expect(rig.biometrics.calls == 0, "nothing to continue from before a key mismatch")

        await rig.lock.unlock()
        await rig.lock.openKeepingSealedRecords()

        #expect(rig.lock.isLocked)
        #expect(check.accepted == 0)
        #expect(rig.keys.status == .locked)
    }
}
