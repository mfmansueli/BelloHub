//
//  ClientFormToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The client form's toasts with the real service (docs/plans/toasts.md 2.4, C06 to C10): the edit screen pops back,
/// so the toast says what happened, and Archive offers an Undo that really brings her back.
@MainActor
@Suite("ClientFormViewModel toasts", .serialized)
struct ClientFormToastTests {
    private func editModel(
        _ world: ClientsWorld, _ client: Client, toasts: ToastRig, networkWaits: (@MainActor () -> Bool)? = nil
    ) async -> ClientFormViewModel {
        let model = ClientFormViewModel(
            mode: .edit(clientID: client.id), registrar: ClientRegistrationService(vault: world.vault),
            vault: world.vault, profile: world.profile, regions: world.regions, toasts: toasts.service,
            networkWaits: networkWaits, now: { TestClock.now }
        )
        await model.load()
        return model
    }

    @Test("Saving an edit says Saved, with no button")
    func saved() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let toasts = ToastRig()
        let model = await editModel(world, ana, toasts: toasts)
        model.draft.name = "Ana C. Costa"

        await model.saveAsync()

        #expect(toasts.message == "Saved" && toasts.kind == .done && toasts.action == nil)
        #expect(toasts.announcer.lines == ["Saved"])
    }

    @Test("Stopping online booking says the booking page follows, or that it waits for the network")
    func bookingSwitch() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa", phone: "+5511981234410")
        try await world.repository.save(ana)
        let toasts = ToastRig()
        let model = await editModel(world, ana, toasts: toasts, networkWaits: { true })
        model.draft.onlineBookingStopped = true

        await model.saveAsync()

        #expect(toasts.message == ClientFormFeedback.savedWaiting.text && toasts.kind == .waiting)
    }

    @Test("Archive says Archived with Undo; Undo saves her back in the lists")
    func archiveUndo() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let toasts = ToastRig()
        let model = await editModel(world, ana, toasts: toasts)

        await model.setArchivedAsync(true)

        #expect(toasts.message == "Archived" && toasts.action == .undo)
        #expect(try await world.repository.client(id: ana.id)?.isArchived == true)

        toasts.service.performAction()
        #expect(await Wait.untilMain { toasts.message == "Restored" })
        #expect(try await world.repository.client(id: ana.id)?.isArchived == false)
    }

    @Test("Restore says Restored")
    func restore() async throws {
        let world = try await ClientsWorld.make()
        var ana = makeListedClient(name: "Ana Costa")
        ana.isArchived = true
        try await world.repository.save(ana)
        let toasts = ToastRig()
        let model = await editModel(world, ana, toasts: toasts)

        await model.setArchivedAsync(false)

        #expect(model.finish == .restored(ana.id) && toasts.message == "Restored")
    }

    @Test("A field with a problem, maybe out of view, is a toast that points at the red fields")
    func checkFields() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let toasts = ToastRig()
        let model = await editModel(world, ana, toasts: toasts)
        model.draft.email = "not an e-mail"
        model.draft.confirmEmail = "not an e-mail"

        await model.setArchivedAsync(true)

        #expect(toasts.message == ClientFormFeedback.checkFields.text && toasts.kind == .problem)
        #expect(model.finish == nil && model.errorMessage == nil)
    }

    @Test("A new tag that cannot be saved is a toast, not the \"could not load\" alert")
    func tagFailure() async throws {
        let (vault, profile) = ClientsWorld.unavailable()
        let toasts = ToastRig()
        let model = ClientFormViewModel(
            mode: .new, registrar: FakeClientRegistrar(), vault: vault, profile: profile, toasts: toasts.service
        )

        await model.addTag(named: "Bridal")

        #expect(toasts.message == ClientFormFeedback.tagFailed.text && model.errorMessage == nil)
    }
}
