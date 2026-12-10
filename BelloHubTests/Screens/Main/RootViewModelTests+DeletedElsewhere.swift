//
//  RootViewModelTests+DeletedElsewhere.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her account deleted on another of her devices (L3, docs/plans/multi-device-2026-12.md).
extension RootViewModelTests {
    // MARK: - Deleted on another device (L3)

    @Test("An account deleted elsewhere shows its notice; Got it erases this iPhone's copy and goes to the start")
    func deletedElsewhereGoesToTheStart() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }
        await rig.model.start()
        rig.session.markDeletedElsewhere()
        #expect(rig.model.stage == .deletedElsewhere)

        var erased = false
        await rig.model.leaveDeletedAccount { erased = true }
        #expect(erased)
        #expect(rig.model.stage == .welcome)
        #expect(!rig.session.wasDeletedElsewhere)
    }

    @Test("A wipe that fails still ends the deleted account's session")
    func deletedElsewhereWipeFails() async throws {
        let rig = makeRig()
        defer { rig.cleanUp() }
        await rig.model.start()
        rig.session.markDeletedElsewhere()
        await rig.model.leaveDeletedAccount { throw VaultRepositoryError.unavailable }
        #expect(rig.model.stage == .welcome)
    }
}
