//
//  AppLockServiceTests+ConfirmOwner.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Hand back and Continue in client mode (P4, D240): only her Face ID or passcode lets her back.
extension AppLockServiceTests {
    @Test("Her Face ID, or an iPhone that cannot ask, lets her back; a failed or cancelled check does not")
    func confirmOwner() async {
        for (result, expected) in [
            (BiometricResult.success, true), (.unavailable, true), (.failed, false), (.cancelled, false)
        ] {
            let rig = makeRig([result])
            defer { rig.defaults.removePersistentDomain(forName: rig.suite) }
            #expect(await rig.lock.confirmOwner() == expected, "\(result)")
            #expect(rig.biometrics.calls == 1)
        }
    }
}
