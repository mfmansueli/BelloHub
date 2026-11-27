//
//  CloudKitMonitorsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CloudKit
import CoreData
import Foundation
import Testing

/// The three files that read CloudKit (D102): the errors the mirroring wraps, the account status, and which events
/// reload the vault's lists.
@Suite("CloudKit monitors")
struct CloudKitMonitorsTests {
    @Test("A full iCloud or a signed-out account inside a partial failure is not a generic failure")
    func partialFailure() {
        let record = CKRecord.ID(recordName: "CD_VaultItem_1")
        let full = CKError(.partialFailure, userInfo: [CKPartialErrorsByItemIDKey: [record: CKError(.quotaExceeded)]])
        let signedOut = CKError(
            .partialFailure, userInfo: [CKPartialErrorsByItemIDKey: [record: CKError(.notAuthenticated)]]
        )
        let other = CKError(.partialFailure, userInfo: [CKPartialErrorsByItemIDKey: [record: CKError(.zoneBusy)]])

        #expect(CloudKitSyncMonitor.failure(for: full) == .quotaExceeded)
        #expect(CloudKitSyncMonitor.failure(for: signedOut) == .notSignedIn)
        #expect(CloudKitSyncMonitor.failure(for: other) == .other)
    }

    @Test("A CloudKit error wrapped in an NSError by the mirroring is still read")
    func wrapped() {
        let wrapped = NSError(domain: NSCocoaErrorDomain, code: 134_400,
                              userInfo: [NSUnderlyingErrorKey: CKError(.quotaExceeded)])

        #expect(CloudKitSyncMonitor.failure(for: wrapped) == .quotaExceeded)
    }

    @Test("Every account status maps to the state the status reads",
          arguments: [(CKAccountStatus.available, ICloudAccountState.available), (.noAccount, .noAccount),
                      (.restricted, .restricted), (.temporarilyUnavailable, .temporarilyUnavailable),
                      (.couldNotDetermine, .unknown)])
    func accountStatus(status: CKAccountStatus, expected: ICloudAccountState) {
        #expect(CloudKitAccountMonitor.map(status) == expected)
    }

    @Test("Only a finished, successful import reloads the lists")
    func importRelay() {
        #expect(CloudKitImportRelay.announces(type: .import, finished: true, succeeded: true))
        #expect(!CloudKitImportRelay.announces(type: .import, finished: false, succeeded: false))
        #expect(!CloudKitImportRelay.announces(type: .import, finished: true, succeeded: false))
        #expect(!CloudKitImportRelay.announces(type: .export, finished: true, succeeded: true))
        #expect(!CloudKitImportRelay.announces(type: .setup, finished: true, succeeded: true))
    }
}
