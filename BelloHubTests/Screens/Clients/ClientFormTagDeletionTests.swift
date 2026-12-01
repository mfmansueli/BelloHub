//
//  ClientFormTagDeletionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A tag deleted from the form's pushed tag list (owner, 2026-11-28): it leaves the form's choice, and an edit that
/// changed nothing else stays unchanged, since the vault already took the tag off every client.
@MainActor
@Suite("ClientFormViewModel (tag deleted)", .serialized)
struct ClientFormTagDeletionTests {
    @Test("A new client's form drops a deleted tag and keeps the others")
    func newClientDropsTag() async throws {
        let world = try await ClientsWorld.make()
        let model = ClientFormViewModel(
            mode: .new, registrar: FakeClientRegistrar(), vault: world.vault, profile: world.profile,
            regions: world.regions, now: { TestClock.now }
        )
        model.toggleTag(world.tags[0].id)
        model.toggleTag(world.tags[1].id)

        model.tagDeleted(world.tags[0].id)

        #expect(model.draft.tagIDs == [world.tags[1].id])
    }

    @Test("Editing a client, a deleted tag leaves the choice and the form still has nothing to save")
    func editStaysClean() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa", tagIDs: [world.tags[0].id, world.tags[2].id])
        try await world.repository.save(ana)
        let model = ClientFormViewModel(
            mode: .edit(clientID: ana.id), registrar: FakeClientRegistrar(), vault: world.vault,
            profile: world.profile, regions: world.regions, now: { TestClock.now }
        )
        await model.load()

        model.tagDeleted(world.tags[0].id)

        #expect(model.draft.tagIDs == [world.tags[2].id])
        #expect(!model.isDirty && !model.canSave)
    }
}
