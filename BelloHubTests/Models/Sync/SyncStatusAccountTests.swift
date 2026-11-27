//
//  SyncStatusAccountTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D102: the iCloud account read at launch and after each change (`SyncStatusReducer.reduce(_:account:)`), and which
/// statuses count as syncing with an account (`SyncStatus.syncsWithAccount`, the onboarding's iCloud restore).
@Suite("SyncStatus and the iCloud account")
struct SyncStatusAccountTests {
    private let now = TestClock.now

    @Test("No account, a restriction or a password to enter again stop the sync, whatever it showed",
          arguments: [ICloudAccountState.noAccount, .restricted, .temporarilyUnavailable])
    func unavailable(account: ICloudAccountState) {
        #expect(SyncStatusReducer.reduce(.synced(now), account: account) == .iCloudUnavailable)
        #expect(SyncStatusReducer.reduce(.iCloudFull, account: account) == .iCloudUnavailable)
    }

    @Test("An account that is back reads as syncing until the next step; otherwise the status stays")
    func available() {
        #expect(SyncStatusReducer.reduce(.iCloudUnavailable, account: .available) == .syncing)
        #expect(SyncStatusReducer.reduce(.synced(now), account: .available) == .synced(now))
        #expect(SyncStatusReducer.reduce(.iCloudFull, account: .available) == .iCloudFull)
    }

    @Test("An account CloudKit could not read changes nothing")
    func unknown() {
        #expect(SyncStatusReducer.reduce(.offline, account: .unknown) == .offline)
        #expect(SyncStatusReducer.reduce(.iCloudUnavailable, account: .unknown) == .iCloudUnavailable)
    }

    @Test("Offline, full or failing still sync with an account; off and signed out do not",
          arguments: [(SyncStatus.synced(nil), true), (.syncing, true), (.offline, true), (.iCloudFull, true),
                      (.error, true), (.localOnly, false), (.iCloudUnavailable, false)])
    func syncsWithAccount(status: SyncStatus, expected: Bool) {
        #expect(status.syncsWithAccount == expected)
    }
}
