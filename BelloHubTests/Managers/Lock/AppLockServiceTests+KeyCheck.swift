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
    }}
