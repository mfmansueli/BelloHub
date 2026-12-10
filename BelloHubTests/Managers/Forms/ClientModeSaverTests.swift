//
//  ClientModeSaverTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The save path of client mode (P4, D240): what the view model files reaches this iPhone's vault, and the version
/// signed or answered is locked as used, as a link locks it.
@MainActor
@Suite("ClientModeSaver")
struct ClientModeSaverTests {
    private struct Rig {
        let saver: ClientModeSaver
        let repository: InMemoryClientRecordRepository
        let forms: FormsService
    }

    private func makeRig(_ form: CustomForm) async throws -> Rig {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(form)
        let forms = FormsService(
            repository: repository, access: { FormsAccess(hasPro: true, isKnown: true) }, now: { formsNow }
        )
        try await forms.load()
        let saver = ClientModeSaver(vault: VaultService(repository: repository), forms: forms, responses: nil)
        return Rig(saver: saver, repository: repository, forms: forms)
    }

    @Test("A consent signed here lands in the client's consents and locks its version")
    func savesConsent() async throws {
        let form = makeClientModeConsent(usedAt: nil)
        let rig = try await makeRig(form)
        let (saver, repository, forms) = (rig.saver, rig.repository, rig.forms)
        let record = try #require(ClientModeFiling.consent(
            of: form, clientID: clientModeClientID, state: makeCompleteConsentState(), id: makeID(900), now: formsNow
        ))
        try await saver.save(record)
        let kept = await repository.consents(for: clientModeClientID)
        #expect(kept.map(\.id) == [makeID(900)])
        #expect(kept.first?.source == .inPerson)
        #expect(forms.version(2, of: form.formID)?.isUsed == true)
    }

    @Test("A form filled here lands with its photos, waiting in To review")
    func savesForm() async throws {
        let form = CustomForm(
            formID: makeID(820), version: 3, title: "Before the peel", questions: makeClientModeForm().questions,
            createdAt: formsNow
        )
        let rig = try await makeRig(form)
        let (saver, repository, forms) = (rig.saver, rig.repository, rig.forms)
        var answers = ClientModeAnswers()
        answers.photos[makeID(825)] = [0: clientModePhoto]
        let filing = ClientModeFiling.form(
            form, clientID: clientModeClientID, answers: answers, locale: Locale(identifier: "en"), now: formsNow
        )
        try await saver.save(filing)
        let responses = await repository.formResponses(for: clientModeClientID)
        #expect(responses.count == 1)
        #expect(responses.first?.reviewedAt == nil)
        #expect(await repository.photos(for: clientModeClientID).count == 1)
        #expect(forms.version(3, of: form.formID)?.isUsed == true)
    }
}
