//
//  SharedLimitsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Limits the app states to her that the server applies, read from the server's shared file
/// (`firebase/functions/contracts/limits.json`, copied into the test bundle by `scripts/sync-server-contract.sh`). The
/// server's `sharedLimits.test.ts` checks the same file against `MOVED_SLUG_DAYS`, so the two sides cannot drift.
@Suite("Shared limits")
struct SharedLimitsTests {
    private final class BundleToken {}

    @Test("The address-change warning promises the redirect the server keeps (365 days, D62-10, D66)")
    func redirectDays() throws {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "limits", withExtension: "json"))
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
        let days = try #require(object?["movedSlugDays"] as? Int)
        #expect(AddressChangeRule.redirectDays == days)
    }
}
