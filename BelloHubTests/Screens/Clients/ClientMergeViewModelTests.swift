//
//  ClientMergeViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("ClientMergeViewModel", .serialized)
struct ClientMergeViewModelTests {
    private func makeWorld(with clients: [Client]) async throws -> ClientsWorld {
        let world = try await ClientsWorld.make()
        for client in clients { try await world.repository.save(client) }
        return world
    }

    @Test("The picker offers every other profile in reading order, never the one being kept")
    func candidates() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let world = try await makeWorld(with: [kept, makeListedClient(name: "Zoe"), makeListedClient(name: "Ana C.")])
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)

        await model.load()

        #expect(model.kept?.name == "Ana Costa")
        #expect(model.results.map(\.name) == ["Ana C.", "Zoe"])
        #expect(!model.isLoading && !model.hasNoCandidates)
    }

    @Test("Search narrows the profiles by name, phone or tag")
    func search() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let tag = Tag(id: UUID(), name: "Bridal", colorToken: "rose", position: 0)
        let world = try await makeWorld(with: [
            kept, makeListedClient(name: "Ana C.", phone: "+5511981234410"),
            makeListedClient(name: "Zoe", tagIDs: [tag.id])
        ])
        try await world.repository.save(tag)
        await world.profile.load()
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)
        await model.load()

        model.searchText = "98123"
        #expect(model.results.map(\.name) == ["Ana C."])

        model.searchText = "bridal"
        #expect(model.results.map(\.name) == ["Zoe"])
    }

    @Test("With no other profile the sheet says there is no one to merge with")
    func noCandidates() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let world = try await makeWorld(with: [kept])
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)

        await model.load()

        #expect(model.hasNoCandidates)
    }

    @Test("Two different phones are asked; the one she chooses is the one the merged client keeps")
    func asksOnARealConflict() async throws {
        let kept = makeListedClient(name: "Ana Costa", phone: "+5511981234410")
        let other = makeListedClient(name: "Ana Costa", phone: "+5511970001111", email: "ana@other.com")
        let world = try await makeWorld(with: [kept, other])
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)
        await model.load()
        model.chosen = other
        #expect(model.conflicts == [.phone])

        model.choose(.phone, fromMerged: true)
        await model.mergeAsync(other)

        let stored = try #require(try await world.repository.client(id: kept.id))
        #expect(stored.phoneE164 == "+5511970001111")
        #expect(stored.email == "ana@other.com", "a value only one profile has is kept without asking")
    }

    @Test("After a merge the other profile's links and answers are read again as this client's")
    func formsFollowTheMerge() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let other = makeListedClient(name: "Ana C.")
        let world = try await makeWorld(with: [kept, other])
        try await world.repository.save(makeFormLink(clientID: other.id))
        _ = try await world.repository.importFormResponse(makeFormResponse(clientID: other.id))
        let links = FormLinkService(
            vault: world.vault, inbox: FakeInboxRepository(), queue: nil, now: { formsNow }
        )
        let responses = FormResponseService(vault: world.vault, now: { formsNow })
        await links.load()
        await responses.load()
        #expect(links.links.map(\.clientID) == [other.id] && responses.newResponses.map(\.clientID) == [other.id])
        let model = ClientMergeViewModel(
            keptID: kept.id, vault: world.vault, profile: world.profile, formLinks: links, formResponses: responses
        )
        await model.load()

        await model.mergeAsync(other)

        #expect(await Wait.untilMain { links.links.map(\.clientID) == [kept.id] })
        #expect(await Wait.untilMain { responses.newResponses.map(\.clientID) == [kept.id] })
    }

    @Test("Choosing another profile forgets the answers given for the first one")
    func answersFollowTheChosenProfile() async throws {
        let kept = makeListedClient(name: "Ana Costa", phone: "+5511981234410")
        let first = makeListedClient(name: "Ana C.", phone: "+5511970001111")
        let second = makeListedClient(name: "Ana Maria", phone: "+5511970002222")
        let world = try await makeWorld(with: [kept, first, second])
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)
        await model.load()
        model.chosen = first
        model.choose(.phone, fromMerged: true)

        model.chosen = second

        #expect(!model.takesMerged(.phone))
    }

    @Test("Merging moves the other profile's records to the kept one and deletes the other")
    func merges() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let other = makeListedClient(name: "Ana C.")
        let world = try await makeWorld(with: [kept, other])
        try await world.repository.save(makeAppointment(clientID: other.id, daysFromNow: -10))
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)
        await model.load()
        model.chosen = other

        await model.mergeAsync(other)

        #expect(model.didMerge && model.errorMessage == nil)
        #expect(try await world.repository.client(id: other.id) == nil)
        #expect(try await world.repository.appointments(for: kept.id).count == 1)
        #expect(try await world.repository.registrationLedger().count == 2, "a merge never frees a registration")
    }

    @Test("A merge that cannot happen is an error and changes nothing")
    func mergeFails() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let world = try await makeWorld(with: [kept])
        let model = ClientMergeViewModel(keptID: kept.id, vault: world.vault, profile: world.profile)
        await model.load()

        await model.mergeAsync(makeListedClient(name: "Not in the vault"))

        #expect(!model.didMerge && model.errorMessage != nil)
        #expect(try await world.repository.allClients().count == 1)
        model.dismissError()
        #expect(model.errorMessage == nil)
    }

    @Test("A vault that cannot be opened is an error")
    func unavailable() async {
        let (vault, profile) = ClientsWorld.unavailable()
        let model = ClientMergeViewModel(keptID: UUID(), vault: vault, profile: profile)

        await model.load()

        #expect(model.errorMessage != nil && !model.isLoading && !model.hasNoCandidates)
    }

    // MARK: - Toasts (toasts.md 2.4, C14)

    @Test("A merge says Profiles merged, with no Undo; a vault that is not open is a problem toast")
    func mergeToasts() async throws {
        let kept = makeListedClient(name: "Ana Costa")
        let other = makeListedClient(name: "Ana C.")
        let world = try await makeWorld(with: [kept, other])
        let toasts = ToastRig()
        let model = ClientMergeViewModel(
            keptID: kept.id, vault: world.vault, profile: world.profile, toasts: toasts.service
        )
        await model.load()

        await model.mergeAsync(other)

        #expect(model.didMerge && toasts.message == "Profiles merged" && toasts.action == nil)

        let (vault, profile) = ClientsWorld.unavailable()
        let failing = ClientMergeViewModel(keptID: kept.id, vault: vault, profile: profile, toasts: toasts.service)
        await failing.mergeAsync(other)
        #expect(!failing.didMerge && toasts.message == "Couldn't merge the profiles" && toasts.kind == .problem)
    }
}
