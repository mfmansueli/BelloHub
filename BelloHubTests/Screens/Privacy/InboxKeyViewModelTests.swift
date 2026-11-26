//
//  InboxKeyViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Privacy > Replace form key: the new key's code once the server took it, one line for offline and one for any other
/// failure, and nothing changed when it failed.
@MainActor
@Suite("InboxKeyViewModel")
struct InboxKeyViewModelTests {
    private struct World {
        let keys: KeyManager
        let rig: PublishingRig
        let viewModel: InboxKeyViewModel
    }

    private func makeWorld() throws -> World {
        let keys = KeyManager(store: InMemoryKeyStore(seed: VaultVectors.entropy))
        try keys.prepare(createIfMissing: false)
        let rig = PublishingRig(keys: keys)
        return World(keys: keys, rig: rig, viewModel: InboxKeyViewModel(publishing: rig.service))
    }

    @Test("A replacement shows the new key's code and leaves no error")
    func replaced() async throws {
        let world = try makeWorld()
        defer { world.rig.cleanUp() }

        await world.viewModel.replaceAsync()

        #expect(world.viewModel.replacedKeyID == (try world.keys.currentInboxPublicKey().keyId))
        #expect(world.keys.inboxGeneration == 2)
        #expect(world.viewModel.errorMessage == nil)
        #expect(!world.viewModel.isReplacing)
    }

    @Test("Offline says so, and the key stays as it was")
    func offline() async throws {
        let world = try makeWorld()
        defer { world.rig.cleanUp() }
        await world.rig.repository.setFailure(.unreachable)

        await world.viewModel.replaceAsync()

        #expect(world.viewModel.errorMessage == InboxKeyViewModel.message(for: .offline))
        #expect(world.viewModel.replacedKeyID == nil)
        #expect(world.keys.inboxGeneration == 1)
    }

    @Test("Any other failure reads the general line, different from the offline one")
    func refused() async throws {
        let world = try makeWorld()
        defer { world.rig.cleanUp() }
        await world.rig.repository.setFailure(.rejected)

        await world.viewModel.replaceAsync()

        #expect(world.viewModel.errorMessage == InboxKeyViewModel.message(for: .rejected))
        #expect(InboxKeyViewModel.message(for: .rejected) != InboxKeyViewModel.message(for: .offline))
        #expect(world.keys.inboxGeneration == 1)
    }

    @Test("A second tap while one replacement runs starts nothing")
    func reentrancy() async throws {
        let world = try makeWorld()
        defer { world.rig.cleanUp() }
        await world.rig.repository.setDelay(.milliseconds(200))

        world.viewModel.replace()
        #expect(await Wait.untilMain { world.viewModel.isReplacing })
        await world.viewModel.replaceAsync()
        #expect(await Wait.untilMain { !world.viewModel.isReplacing && world.viewModel.replacedKeyID != nil })

        #expect(await world.rig.repository.inboxKeys.count == 1)
        #expect(world.keys.inboxGeneration == 2)
    }
}
