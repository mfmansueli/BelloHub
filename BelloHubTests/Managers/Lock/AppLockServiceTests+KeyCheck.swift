//
//  AppLockServiceTests+KeyCheck.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D201: a key on this iPhone that opens none of her records (her second iPhone, 2026-12-07).
extension AppLockServiceTests {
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
        #expect(rig.lock.keyOpensNone, "her booking page is not published from this iPhone")
        rig.lock.lockNow()
        #expect(rig.lock.keyOpensNone, "locking again keeps what the check found")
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
        #expect(!rig.lock.keyOpensNone)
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

    @Test("A new key (K23): after Face ID the account's key is replaced, then the app opens with it")
    func startWithNewKey() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()
        #expect(rig.lock.failure == .keyMismatch)

        let refusal = await rig.lock.startWithNewKey { nil }

        #expect(refusal == nil)
        #expect(!rig.lock.isLocked)
        #expect(check.accepted == 1)
        #expect(rig.biometrics.calls == 2, "the face is asked again right before the key changes")
    }

    @Test("A new key the server refuses (SEC-07) keeps the app locked and the keys out of memory")
    func newKeyRefusedStaysLocked() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .success], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        await rig.lock.unlock()

        let refusal = await rig.lock.startWithNewKey { .recentSignInRequired }

        #expect(refusal == .recentSignInRequired)
        #expect(rig.lock.isLocked)
        #expect(check.accepted == 0)
        #expect(rig.keys.status != .unlocked)
    }

    @Test("A new key is never made without her face, and not before a key problem")
    func newKeyNeedsHerFace() async {
        let check = FakeVaultKeyCheck(opens: false)
        let rig = makeRig([.success, .failed], keyCheck: check)
        defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
        await rig.lock.prepareForLaunch()
        _ = await rig.lock.startWithNewKey { nil }
        #expect(rig.biometrics.calls == 0, "nothing to replace before a key problem")

        await rig.lock.unlock()
        var replaced = false
        _ = await rig.lock.startWithNewKey {
            replaced = true
            return nil
        }

        #expect(!replaced)
        #expect(rig.lock.isLocked)
        #expect(check.accepted == 0)
    }
}
