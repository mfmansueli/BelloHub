//
//  ConsentLinkFilingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 G5, D191: a signature becomes a signed consent record by itself, tied to the exact words signed.
@Suite("ConsentLinkFiling")
struct ConsentLinkFilingTests {
    @Test("A signature files a signed link record with the version, the hash, the name, the drawing and the selfie")
    func filesSigned() throws {
        let form = makeConsentForm()
        let link = makeConsentLink(form: form)
        let record = try ConsentLinkFiling.record(
            from: try makeSignaturePayload(form: form, link: link), link: link, form: form, receivedAt: formsNow
        )
        #expect(record.id == link.id, "one link, one record: filing again writes the same one")
        #expect(record.clientID == link.clientID && record.isSigned && record.source == .link)
        #expect(record.consentFormID == form.formID && record.textVersion == 1)
        #expect(record.textHash == form.consent?.hash && record.signedName == "Marina Costa" && record.guardian == nil)
        #expect(record.signature?.drawing == tinySignaturePNG && record.signature?.selfie == Data([0xFF, 0xD8, 0xFF]))
        #expect(record.label == "Microneedling consent")
        #expect(record.signedAt == PayloadInstant.parse("2026-12-10T17:02:00.000Z"), "signed when she agreed")
    }

    @Test("The status sets itself: Before you start reads it signed")
    func autoStatus() throws {
        let form = makeConsentForm()
        let link = makeConsentLink(form: form)
        let record = try ConsentLinkFiling.record(
            from: try makeSignaturePayload(form: form, link: link), link: link, form: form, receivedAt: formsNow
        )
        #expect(ConsentStatus.make(consents: [record]).signedAt == record.signedAt)
        #expect(ConsentStatus.make(consents: [], waitingLinks: [formsNow]) == .waiting(since: formsNow))
    }

    @Test("For someone under 18 the guardian signs: the signed name is the guardian's")
    func guardianSigns() throws {
        let form = makeConsentForm()
        let link = makeConsentLink(form: form)
        let payload = try makeSignaturePayload(form: form, link: link, changes: [
            "signedName": "Laura Souza", "guardian": ["name": "Ana Souza", "relation": "mother"]
        ])
        let signer = ConsentLinkFiling.signer(of: payload)
        #expect(signer.name == "Ana Souza" && signer.guardian?.relation == .mother)
        let record = try ConsentLinkFiling.record(from: payload, link: link, form: form, receivedAt: formsNow)
        #expect(record.signedName == "Ana Souza" && record.guardian?.name == "Ana Souza")
        let line = ConsentGuardianRules.signerLine(record, locale: Locale(identifier: "en"))
        #expect(line?.contains("Ana Souza") == true)
    }

    @Test("Words that are not this version's, another version, or a form of questions are refused")
    func refusals() throws {
        let form = makeConsentForm()
        let link = makeConsentLink(form: form)
        let otherWords = try makeSignaturePayload(form: form, link: link, changes: [
            "textHash": ConsentTextHash.hash(of: "Other words")
        ])
        #expect(throws: ConsentLinkFiling.Refusal.textChanged) {
            try ConsentLinkFiling.record(from: otherWords, link: link, form: form, receivedAt: formsNow)
        }
        let nextVersion = makeConsentForm(text: "New words", version: 2)
        #expect(throws: ConsentLinkFiling.Refusal.otherConsent) {
            try ConsentLinkFiling.record(
                from: try makeSignaturePayload(form: nextVersion, link: link), link: link, form: nextVersion,
                receivedAt: formsNow
            )
        }
        var questions = form
        questions.kind = .questions
        let payload = try makeSignaturePayload(form: form, link: link)
        #expect(throws: ConsentLinkFiling.Refusal.notAConsent) {
            try ConsentLinkFiling.record(from: payload, link: link, form: questions, receivedAt: formsNow)
        }
    }
}
