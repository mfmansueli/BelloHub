//
//  ClientWhatsAppViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientWhatsAppViewModel")
@MainActor
struct ClientWhatsAppViewModelTests {
    private func makeModel(
        signIn: String? = "+5511981234410", stored: String? = nil
    ) async throws -> (ClientWhatsAppViewModel, BookingSetupService) {
        let service = BookingSetupService(repository: FakeBookingSetupRepository(), now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        if let stored {
            var setup = service.setup
            setup.clientWhatsAppE164 = stored
            try await service.saveSetup(setup)
        }
        let editor = BookingSetupEditor(service: service)
        editor.adoptStored()
        return (ClientWhatsAppViewModel(editor: editor, regionCode: "BR", signInPhone: signIn), service)
    }

    @Test("It starts with her sign-in phone, shown, and nothing saved yet")
    func prefilled() async throws {
        let (model, service) = try await makeModel()
        #expect(model.phone.text == "(11) 98123-4410" && model.phone.callingCode == "55")
        #expect(model.isShown)
        #expect(service.setup.clientWhatsAppE164 == nil)
    }

    @Test("With no number the field opens empty, not with a plus")
    func opensEmpty() async throws {
        #expect(try await makeModel(signIn: nil).0.phone.isEmpty)
    }

    @Test("A national number is saved in E.164 for her region")
    func savesNational() async throws {
        let (model, service) = try await makeModel()
        model.edit(.typed("(11) 97777-1234"))

        await model.saveAsync()

        #expect(model.failure == nil && model.didSave)
        #expect(service.setup.clientWhatsAppE164 == "+5511977771234")
    }

    @Test("A number that cannot be right stays in the field with why, and nothing is saved")
    func refusesWrong() async throws {
        let (model, service) = try await makeModel()
        model.edit(.typed("123"))

        await model.saveAsync()

        #expect(model.failure == .incomplete)
        #expect(!model.didSave)
        #expect(service.setup.clientWhatsAppE164 == nil)
        model.edit(model.phone)
        #expect(model.failure == nil, "typing again clears it")
    }

    @Test("Showing none stores an empty choice, so the page offers no WhatsApp")
    func hides() async throws {
        let (model, service) = try await makeModel()

        await model.hideAsync()

        #expect(service.setup.clientWhatsAppE164?.isEmpty == true)
        #expect(!model.isShown && model.phone.isEmpty)
    }

    @Test("A stored number her page cannot show stays in the field with why, and is never removed by itself (P7.4b)")
    func oddStoredNumber() async throws {
        for stored in ["+0123456789", "5511977771234", "+55 11 97777-1234"] {
            let (model, service) = try await makeModel(stored: stored)
            #expect(!model.phone.isEmpty && model.failure != nil && !model.isShown, "\(stored)")

            await model.saveAsync()
            #expect(!model.didSave && service.setup.clientWhatsAppE164 == stored)
        }
    }

    @Test("Saving a number she did not touch keeps it as it is, even one the rules refuse now")
    func untouchedNumber() async throws {
        let (model, service) = try await makeModel(stored: "+8109012345678")
        await model.saveAsync()
        #expect(model.didSave && service.setup.clientWhatsAppE164 == "+8109012345678")
    }

    @Test("After a save the field shows the number beside its country, and typing again clears Saved")
    func afterSave() async throws {
        let (model, _) = try await makeModel(signIn: nil)
        #expect(model.phone.country == "BR")
        model.edit(.typed("+33 6 12 34 56 78"))
        await model.saveAsync()
        #expect(model.didSave && model.phone.country == "FR" && !model.phone.text.contains("+"))
        model.edit(.typed("1"))
        #expect(!model.didSave)
    }
}
