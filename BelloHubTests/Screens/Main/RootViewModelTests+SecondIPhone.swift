//
//  RootViewModelTests+SecondIPhone.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her second iPhone (D201, owner's iPhone 15 Pro, 2026-12-07): records that arrive from iCloud before her key.
extension RootViewModelTests {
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
}
