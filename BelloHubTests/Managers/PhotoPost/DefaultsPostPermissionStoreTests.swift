//
//  DefaultsPostPermissionStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DefaultsPostPermissionStore")
struct DefaultsPostPermissionStoreTests {
    @Test("The tick is off at first, remembered, and goes with the account")
    func remembered() throws {
        let suite = "post-permission-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = DefaultsPostPermissionStore(defaults: defaults)
        #expect(!store.isConfirmed())
        store.setConfirmed(true)
        #expect(DefaultsPostPermissionStore(defaults: defaults).isConfirmed())
        #expect(DefaultsKey.clearedOnAccountDeletion.contains(DefaultsKey.photoPostPermission))
    }
}
