//
//  ClientKnowledgeViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("ClientKnowledgeViewModel", .serialized)
struct ClientKnowledgeViewModelTests {
    private func makeClient() -> Client {
        var client = makeListedClient(name: "Ana Costa", importantNote: "Sensitive skin")
        client.sensitivities = ["Cheeks", "Eyes"]
        client.preferences = ["Fragrance-free"]
        client.recurringRequests = ["Gentle pressure"]
        return client
    }

    private func loadedModel(
        _ world: ClientsWorld, registrar: any ClientRegistering, client: Client? = nil
    ) async throws -> (ClientKnowledgeViewModel, Client) {
        let client = client ?? makeClient()
        try await world.repository.save(client)
        let model = ClientKnowledgeViewModel(clientID: client.id, registrar: registrar, vault: world.vault)
        await model.load()
        return (model, client)
    }

    @Test("The screen starts from the lists she wrote")
    func loads() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())

        #expect(model.entries(in: .sensitivities) == ["Cheeks", "Eyes"])
        #expect(model.entries(in: .preferences) == ["Fragrance-free"])
        #expect(model.entries(in: .recurringRequests) == ["Gentle pressure"])
        #expect(model.firstName == "Ana")
        #expect(!model.isLoading && !model.isDirty)
    }

    @Test("Adding puts the entry at the end of its list and clears the field")
    func add() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())
        model.pending[.preferences] = "  Quiet room "

        model.add(to: .preferences)

        #expect(model.entries(in: .preferences) == ["Fragrance-free", "Quiet room"])
        #expect(model.pending[.preferences] == "" && model.isDirty)
    }

    @Test("An entry already on the list is not added twice, and the screen is told which list")
    func addDuplicate() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())
        model.pending[.sensitivities] = "cheeks"

        model.add(to: .sensitivities)

        #expect(model.entries(in: .sensitivities) == ["Cheeks", "Eyes"] && model.duplicateIn == .sensitivities)
    }

    @Test("Ticks in the pushed list add and remove words of that list only (D108)")
    func choose() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())
        let offered = KnowledgeChoice.options(saved: ["Quiet room"], entries: model.entries(in: .preferences))

        model.choose(["Quiet room"], among: offered, in: .preferences)

        #expect(model.entries(in: .preferences) == ["Quiet room"], "Fragrance-free unticked, Quiet room ticked")
        #expect(model.entries(in: .sensitivities) == ["Cheeks", "Eyes"])
        #expect(model.isDirty)
    }

    @Test("A saved word deleted from the pushed list leaves this client's list too, and only that list")
    func savedWordDeleted() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())

        model.savedWordDeleted("fragrance-free", in: .preferences)

        #expect(model.entries(in: .preferences).isEmpty)
        #expect(model.entries(in: .sensitivities) == ["Cheeks", "Eyes"])
        #expect(model.isDirty, "Done saves it; Cancel puts it back")
    }

    @Test("A saved word renamed from the pushed list is renamed on this client, in its place")
    func savedWordRenamed() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())

        model.savedWordRenamed(from: "Cheeks", to: "Cheekbones", in: .sensitivities)

        #expect(model.entries(in: .sensitivities) == ["Cheekbones", "Eyes"])
    }

    @Test("Removing and reordering change only that list")
    func removeAndMove() async throws {
        let world = try await ClientsWorld.make()
        let (model, _) = try await loadedModel(world, registrar: FakeClientRegistrar())

        model.remove(at: IndexSet(integer: 0), from: .sensitivities)
        #expect(model.entries(in: .sensitivities) == ["Eyes"])
        #expect(model.entries(in: .preferences) == ["Fragrance-free"])

        model.pending[.recurringRequests] = "Warm towel"
        model.add(to: .recurringRequests)
        model.move(from: IndexSet(integer: 1), to: 0, in: .recurringRequests)
        #expect(model.entries(in: .recurringRequests) == ["Warm towel", "Gentle pressure"])
    }

    @Test("An entry fixed in place is saved fixed, and one emptied is removed (CLI-17)")
    func editInPlace() async throws {
        let world = try await ClientsWorld.make()
        let gate = ClientRegistrationService(vault: world.vault)
        let (model, client) = try await loadedModel(world, registrar: gate)
        #expect(!model.isDirty)

        model.edit("Cheeks and chin ", at: 0, in: .sensitivities)
        model.edit("", at: 1, in: .sensitivities)
        #expect(model.isDirty)
        await model.doneAsync()

        let stored = try #require(try await world.repository.client(id: client.id))
        #expect(stored.sensitivities == ["Cheeks and chin"])
    }

    @Test("Done saves the lists through the registration gate, as an update, and leaves the note alone")
    func doneSaves() async throws {
        let world = try await ClientsWorld.make()
        let gate = ClientRegistrationService(vault: world.vault)
        let (model, client) = try await loadedModel(world, registrar: gate)
        model.remove(at: IndexSet(integer: 1), from: .sensitivities)
        model.pending[.preferences] = "Quiet room"

        await model.doneAsync()

        #expect(model.isFinished && model.errorMessage == nil)
        let stored = try #require(try await world.repository.client(id: client.id))
        #expect(stored.importantNote == "Sensitive skin")
        #expect(stored.sensitivities == ["Cheeks"])
        #expect(stored.preferences == ["Fragrance-free", "Quiet room"], "a half-typed entry is added by Done, not lost")
        #expect(stored.name == "Ana Costa" && stored.id == client.id)
    }

    @Test("Allergies are a list of their own: added, saved on the client and offered from her saved allergies")
    func allergies() async throws {
        let world = try await ClientsWorld.make()
        let gate = ClientRegistrationService(vault: world.vault)
        let (model, client) = try await loadedModel(world, registrar: gate)
        #expect(model.entries(in: .allergies).isEmpty)
        #expect(KnowledgeSection.allergies.optionContext == .allergy)
        model.pending[.allergies] = " Latex "
        model.add(to: .allergies)
        model.add("Lidocaine", to: .allergies)
        #expect(KnowledgeChoice.chosen(among: ["Latex", "Nickel"], entries: model.entries(in: .allergies)) == ["Latex"])
        #expect(KnowledgeChoice.chosen(among: ["Latex"], entries: model.entries(in: .sensitivities)).isEmpty)

        await model.doneAsync()

        let stored = try #require(try await world.repository.client(id: client.id))
        #expect(stored.allergies == ["Latex", "Lidocaine"])
        #expect(stored.sensitivities == ["Cheeks", "Eyes"], "the other lists stay as they were")
    }

    @Test("Done never counts against the free registrations")
    func doneNeverCounts() async throws {
        let world = try await ClientsWorld.make()
        let gate = ClientRegistrationService(vault: world.vault)
        let (model, _) = try await loadedModel(world, registrar: gate)
        let before = try await world.repository.registrationLedger().count

        await model.doneAsync()

        #expect(try await world.repository.registrationLedger().count == before)
    }

    @Test("A line kept elsewhere while the screen was open is still there after Done")
    func keepsWhatChangedMeanwhile() async throws {
        let world = try await ClientsWorld.make()
        let gate = ClientRegistrationService(vault: world.vault)
        let (model, client) = try await loadedModel(world, registrar: gate)
        let noted = RememberedLines.adding("Loves mint", since: Date(timeIntervalSince1970: 1), id: UUID(), to: client)
        try await world.repository.save(noted)
        model.pending[.preferences] = "Quiet room"

        await model.doneAsync()

        let stored = try #require(try await world.repository.client(id: client.id))
        #expect(stored.rememberedLines == noted.rememberedLines)
        #expect(stored.preferences == ["Fragrance-free", "Quiet room"])
    }

    @Test("When the client cannot be read again, Done saves nothing instead of an older copy, and says so")
    func neverSavesAnOlderCopy() async throws {
        let world = try await ClientsWorld.make()
        let registrar = FakeClientRegistrar()
        let (model, client) = try await loadedModel(world, registrar: registrar)
        model.pending[.preferences] = "Quiet room"
        try await world.repository.deleteClient(id: client.id)

        await model.doneAsync()

        #expect(registrar.registered.isEmpty)
        #expect(!model.isFinished && model.errorMessage != nil)
        #expect(model.pending[.preferences] == "Quiet room", "what she typed is still there")
    }

    @Test("A gate that refuses is an error and the screen stays open")
    func refused() async throws {
        let world = try await ClientsWorld.make()
        let registrar = FakeClientRegistrar()
        registrar.outcome = .needsSubscription
        let (model, _) = try await loadedModel(world, registrar: registrar)

        await model.doneAsync()

        #expect(!model.isFinished && model.errorMessage != nil)
        model.dismissError()
        #expect(model.errorMessage == nil)
    }

    @Test("A client who is gone is said to be gone")
    func missing() async throws {
        let world = try await ClientsWorld.make()
        let model = ClientKnowledgeViewModel(clientID: UUID(), registrar: FakeClientRegistrar(), vault: world.vault)

        await model.load()

        #expect(model.isMissing && model.original == nil && !model.isLoading)
    }

    @Test("A vault that cannot be opened is an error that can be retried")
    func unavailable() async {
        let (vault, _) = ClientsWorld.unavailable()
        let model = ClientKnowledgeViewModel(clientID: UUID(), registrar: FakeClientRegistrar(), vault: vault)

        await model.load()

        #expect(model.errorMessage != nil && !model.isLoading)
        model.retry()
        #expect(await Wait.untilMain { model.errorMessage != nil && !model.isLoading })
    }
}
