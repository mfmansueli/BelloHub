//
//  ClientModeEntryRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientModeEntryRules")
struct ClientModeEntryRulesTests {
    private let form = makeClientModeForm()
    private let consent = makeClientModeConsent()

    @Test("Each door offers its own kind, never an archived one or a consent with nothing to sign")
    func offered() {
        var archived = makeClientModeConsent()
        archived.archivedAt = formsNow
        let empty = makeClientModeConsent(text: "")
        #expect(ClientModeEntryRules.offered([form, consent], kind: .questions).map(\.formID) == [form.formID])
        #expect(ClientModeEntryRules.offered([form, consent], kind: .consent).map(\.formID) == [consent.formID])
        #expect(ClientModeEntryRules.offered([archived, empty], kind: .consent).isEmpty)
    }

    @Test("Sign here leaves out a consent the client signed, by link or here, any version")
    func unsigned() {
        let signed = ConsentRecord(
            id: makeID(900), clientID: clientModeClientID, kind: .treatment, isSigned: true, signedAt: formsNow,
            createdAt: formsNow, label: consent.title, source: .link, consentFormID: consent.formID, textVersion: 1
        )
        var noted = signed
        noted.isSigned = false
        #expect(ClientModeEntryRules.unsigned([consent], records: [signed]).isEmpty)
        #expect(ClientModeEntryRules.unsigned([consent], records: [noted]).map(\.formID) == [consent.formID])
        #expect(ClientModeEntryRules.unsigned([form, consent], records: []).map(\.formID) == [consent.formID])
    }
}
