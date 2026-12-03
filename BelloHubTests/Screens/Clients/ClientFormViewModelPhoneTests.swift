//
//  ClientFormViewModelPhoneTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The phone of a new client: the first problem comes on screen, and the duplicate notice follows the number.
@MainActor
@Suite("ClientFormViewModel (phone)", .serialized)
struct ClientFormViewModelPhoneTests {
    private func newModel(
        _ world: ClientsWorld, registrar: any ClientRegistering = FakeClientRegistrar()
    ) -> ClientFormViewModel {
        ClientFormViewModel(
            mode: .new, registrar: registrar, vault: world.vault, profile: world.profile, now: { TestClock.now }
        )
    }

    private func fillPhone(_ model: ClientFormViewModel, _ phone: String) {
        model.setPhone(.typed(phone))
        model.draft.confirmPhone = .typed(phone)
    }

    @Test("Save shows the first field with a problem, again on every try")
    func revealsTheFirstProblem() async throws {
        let world = try await ClientsWorld.make()
        let model = newModel(world)
        #expect(model.reveal == nil)
        await model.saveAsync()
        #expect(model.reveal?.field == .name && model.reveal?.count == 1)

        model.draft.name = "Ana"
        fillPhone(model, "123")
        await model.saveAsync()
        #expect(model.reveal?.field == .phone && model.reveal?.count == 2)

        model.setPhone(.typed("11 98123-4410"))
        await model.saveAsync()
        #expect(model.reveal?.field == .confirmPhone && model.phoneFailure == nil && model.phoneMismatch)
    }

    @Test("The duplicate notice follows the number, not how it is written")
    func duplicateFollowsTheNumber() async throws {
        let world = try await ClientsWorld.make()
        let registrar = FakeClientRegistrar()
        let existing = UUID()
        registrar.outcome = .duplicate(existingID: existing)
        let model = newModel(world, registrar: registrar)
        model.draft.name = "Ana"
        fillPhone(model, "11 98123-4410")
        await model.saveAsync()

        model.setPhone(.typed("+5511981234410"))
        #expect(model.duplicateNotice == existing)
        model.setPhone(.typed("11 98123-4411"))
        #expect(model.duplicateNotice == nil)
    }
}
