//
//  ClientFormViewModelPhoneTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os
import Testing

/// The phone of a new client: the first problem comes on screen, and the duplicate notice follows the number.
@MainActor
@Suite("ClientFormViewModel (phone)", .serialized)
struct ClientFormViewModelPhoneTests {
    private func newModel(
        _ world: ClientsWorld, registrar: any ClientRegistering = FakeClientRegistrar(),
        phones: any PhoneParsing = JSPhoneEngine.shared
    ) -> ClientFormViewModel {
        ClientFormViewModel(
            mode: .new, registrar: registrar, vault: world.vault, profile: world.profile, phones: phones,
            now: { TestClock.now }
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

    @Test("A phone problem goes away when she edits a phone, and Save looks again")
    func editingClearsTheProblem() async throws {
        let world = try await ClientsWorld.make()
        let model = newModel(world)
        model.draft.name = "Ana"
        fillPhone(model, "119")
        await model.saveAsync()
        #expect(model.phoneFailure == .incomplete)

        model.setPhone(.typed("1198"))
        #expect(model.phoneFailure == nil, "a number is wrong until its last digit")
        await model.saveAsync()
        #expect(model.phoneFailure == .incomplete)

        model.setPhone(.typed("11 98123-4410"))
        await model.saveAsync()
        #expect(model.phoneMismatch)
        model.draft.confirmPhone = .typed("1198123")
        #expect(!model.phoneMismatch)

        model.draft.phone = .typed("")
        model.draft.confirmPhone = .typed("")
        model.draft.name = ""
        await model.saveAsync()
        #expect(model.phoneMissing && model.nameIssue != nil)
        model.setPhone(.typed("1"))
        #expect(!model.phoneMissing && model.nameIssue != nil, "the other problems stay")
    }

    @Test("Try again after the engine could not be loaded loads it, and saves the same number")
    func triesAgain() async throws {
        let world = try await ClientsWorld.make()
        let registrar = FakeClientRegistrar()
        let works = OSAllocatedUnfairLock(initialState: false)
        let time = OSAllocatedUnfairLock(initialState: ContinuousClock.now)
        let engine = JSPhoneEngine(
            files: { works.withLock { $0 } ? PhoneEngineFiles.bundled() : nil },
            // Each look at the clock is a second later.
            now: {
                time.withLock { time in
                    time += .seconds(1)
                    return time
                }
            }
        )
        let model = newModel(world, registrar: registrar, phones: engine)
        model.draft.name = "Ana"
        model.setPhone(PhoneFieldValue(text: "0033612345678", country: "PT"))
        model.draft.confirmPhone = PhoneFieldValue(text: "0033612345678", country: "PT")
        await model.saveAsync()
        #expect(model.phoneFailure == .engineUnavailable && registrar.registered.isEmpty)

        works.withLock { $0 = true }
        await model.saveAsync()
        #expect(registrar.registered.first?.phoneE164 == "+33612345678")
        #expect(model.draft.phone.country == "FR", "the country shown is the one of the number that was saved")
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
