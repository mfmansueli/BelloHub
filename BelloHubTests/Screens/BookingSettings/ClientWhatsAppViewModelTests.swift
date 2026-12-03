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
        signIn: String? = "+5511981234410"
    ) async throws -> (ClientWhatsAppViewModel, BookingSetupService) {
        let service = BookingSetupService(repository: FakeBookingSetupRepository(), now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        let editor = BookingSetupEditor(service: service)
        editor.adoptStored()
        return (ClientWhatsAppViewModel(editor: editor, regionCode: "BR", signInPhone: signIn), service)
    }

    @Test("It starts with her sign-in phone, shown, and nothing saved yet")
    func prefilled() async throws {
        let (model, service) = try await makeModel()
        #expect(model.number.filter(\.isNumber) == "5511981234410")
        #expect(model.isShown)
        #expect(service.setup.clientWhatsAppE164 == nil)
    }

    @Test("With no number the field opens empty, not with a plus")
    func opensEmpty() async throws {
        #expect(try await makeModel(signIn: nil).0.number.isEmpty)
    }

    @Test("A national number is saved in E.164 for her region")
    func savesNational() async throws {
        let (model, service) = try await makeModel()
        model.number = "(11) 97777-1234"

        await model.saveAsync()

        #expect(model.failure == nil && model.didSave)
        #expect(service.setup.clientWhatsAppE164 == "+5511977771234")
    }

    @Test("A number that cannot be right stays in the field with why, and nothing is saved")
    func refusesWrong() async throws {
        let (model, service) = try await makeModel()
        model.number = "123"

        await model.saveAsync()

        #expect(model.failure == .incomplete)
        #expect(!model.didSave)
        #expect(service.setup.clientWhatsAppE164 == nil)
        model.edited()
        #expect(model.failure == nil, "typing again clears it")
    }

    @Test("Showing none stores an empty choice, so the page offers no WhatsApp")
    func hides() async throws {
        let (model, service) = try await makeModel()

        await model.hideAsync()

        #expect(service.setup.clientWhatsAppE164?.isEmpty == true)
        #expect(!model.isShown && model.number.isEmpty)
    }
}
