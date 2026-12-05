//
//  ClientWhatsAppViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// WhatsApp for clients (docs/plans/toasts.md S24): a save or a hide is said to VoiceOver; a number that cannot be
/// checked (the phone rules could not be read) says it was not saved instead of a button that does nothing.
@Suite("ClientWhatsAppViewModel toasts")
@MainActor
struct ClientWhatsAppViewModelToastTests {
    private struct Rig {
        let model: ClientWhatsAppViewModel
        let probe: SettingsToastProbe
        let service: BookingSetupService
    }

    private func make(
        phones: any PhoneParsing = JSPhoneEngine.shared
    ) async throws -> Rig {
        let service = BookingSetupService(repository: FakeBookingSetupRepository(), now: { TestClock.now })
        try await service.load(timeZoneID: "America/Sao_Paulo")
        let editor = BookingSetupEditor(service: service)
        let probe = SettingsToastProbe()
        let model = ClientWhatsAppViewModel(
            editor: editor, regionCode: "BR", signInPhone: "+5511981234410", phones: phones, toasts: probe.service
        )
        return Rig(model: model, probe: probe, service: service)
    }

    @Test("Saving the number and hiding it are said to VoiceOver")
    func announces() async throws {
        let rig = try await make()
        let (model, probe, _) = (rig.model, rig.probe, rig.service)
        model.edit(.typed("(11) 97777-1234"))
        await model.saveAsync()
        #expect(model.didSave && probe.spoken == [BookingSettingsToast.whatsAppSaved.message])
        await model.hideAsync()
        #expect(probe.spoken.last == BookingSettingsToast.whatsAppHidden.message && probe.current == nil)
    }

    @Test("Without the phone rules the number is not saved and a problem toast says so")
    func noPhoneRules() async throws {
        let rig = try await make(phones: FakePhoneParsing())
        let (model, probe, service) = (rig.model, rig.probe, rig.service)
        model.edit(.typed("(11) 97777-1234"))
        await model.saveAsync()
        #expect(!model.didSave && service.setup.clientWhatsAppE164 == nil)
        #expect(probe.kind == .problem && probe.message == BookingSettingsToast.whatsAppNotSaved.message)
    }

    @Test("A wrong number stays in the field with why, and nothing is announced")
    func wrongNumber() async throws {
        let rig = try await make()
        let (model, probe, _) = (rig.model, rig.probe, rig.service)
        model.edit(.typed("123"))
        await model.saveAsync()
        #expect(model.failure == .incomplete && probe.spoken.isEmpty)
    }
}
