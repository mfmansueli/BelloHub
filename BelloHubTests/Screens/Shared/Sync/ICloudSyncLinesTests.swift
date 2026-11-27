//
//  ICloudSyncLinesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What Privacy and Home say about the vault's iCloud sync (D102, docs/13 flow 19).
@Suite("ICloudSyncLines")
struct ICloudSyncLinesTests {
    private static let statuses: [SyncStatus] = [
        .synced(TestClock.now), .syncing, .offline, .iCloudUnavailable, .iCloudFull, .error, .localOnly
    ]

    @Test("Every status has its own line in Privacy, and every line is in the catalog in English")
    func privacyLines() {
        let keys = Self.statuses.map(ICloudSyncLines.privacyKey)

        #expect(Set(keys).count == Self.statuses.count)
        for key in keys {
            let english = String(localized: String.LocalizationValue(key), locale: Locale(identifier: "en"))
            #expect(english != key, "\(key) is missing from the catalog")
        }
        #expect(ICloudSyncLines.privacyKey(.synced(nil)) == "privacy.icloud.status.synced")
        #expect(ICloudSyncLines.privacyKey(.iCloudFull) == "privacy.icloud.status.full")
    }

    @Test("Home speaks only when iCloud is full", arguments: statuses)
    func homeNotice(status: SyncStatus) {
        #expect(ICloudSyncLines.showsHomeNotice(status) == (status == .iCloudFull))
    }
}
