//
//  PrivacyWhereFactsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PrivacyWhereFacts")
struct PrivacyWhereFactsTests {
    @Test("The iPhone fact follows iCloud, and the lock line names how it opens")
    func deviceKeys() {
        #expect(PrivacyWhereFacts.deviceKeys(syncOn: true, lockOn: false, biometry: .faceID)
            == ["privacy.where.icloudOn"])
        #expect(PrivacyWhereFacts.deviceKeys(syncOn: false, lockOn: true, biometry: .faceID)
            == ["privacy.where.icloudOff", "privacy.where.lockedFaceID"])
        #expect(PrivacyWhereFacts.deviceKeys(syncOn: true, lockOn: true, biometry: .touchID).last
            == "privacy.where.lockedTouchID")
        #expect(PrivacyWhereFacts.deviceKeys(syncOn: true, lockOn: true, biometry: .passcodeOnly).last
            == "privacy.where.lockedPasscode")
    }
}
