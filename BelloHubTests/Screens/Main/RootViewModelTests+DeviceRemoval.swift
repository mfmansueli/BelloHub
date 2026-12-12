//
//  RootViewModelTests+DeviceRemoval.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import LocalAuthentication
import Testing

// MARK: - This iPhone removed by her other device (D345, security checklist 1), SEC-15, SEC-28

extension RootViewModelTests {
    @Test("Removal drops only this iPhone's copy: the synced key and her records stay, and she is signed out")
    func removalIsALocalDrop() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }
        _ = try await rig.repository.save(makeClient())
        await rig.model.start()

        rig.model.dropAfterRemoval(refused: true, defaults: rig.defaults)

        // Never deleteSeed: the seed is in her iCloud Keychain, and every device of hers reads the same one.
        #expect(try rig.store.loadSeed() == Self.seed)
        // Never wipeEverything or an item deletion: the records are still where her other devices read them.
        #expect(await rig.repository.allClients().count == 1)
        #expect(rig.keys.status != .unlocked)
        #expect(rig.session.user == nil)
        #expect(rig.defaults.string(forKey: DefaultsKey.removedHereNotice) == RemovedHereNotice.refused.rawValue)
    }

    @Test("SEC-15: a sign-in after Locked waits for Face ID when the lock is on")
    func signInAfterLockedAsksFaceID() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }
        try rig.keys.prepare(createIfMissing: false)

        await rig.lock.openAfterSignIn()

        #expect(rig.lock.isLocked)
        #expect(rig.keys.status != .unlocked)
    }

    @Test("SEC-28: only an iPhone with no passcode cannot be asked; any other refusal is a failed check")
    func onlyNoPasscodeIsUnavailable() {
        let noPasscode = NSError(domain: LAErrorDomain, code: LAError.Code.passcodeNotSet.rawValue)
        let noBiometry = NSError(domain: LAErrorDomain, code: LAError.Code.biometryNotAvailable.rawValue)
        #expect(LocalAuthenticationBiometrics.result(forPolicyError: noPasscode) == .unavailable)
        #expect(LocalAuthenticationBiometrics.result(forPolicyError: noBiometry) == .failed)
        #expect(LocalAuthenticationBiometrics.result(forPolicyError: nil) == .failed)
    }
}
