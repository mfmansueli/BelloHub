//
//  FormSendCreateDoorsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("FormSendCreateDoors")
struct FormSendCreateDoorsTests {
    @Test func aFormOffersBlankAndFromATemplate() {
        #expect(FormSendCreateDoors.doors(for: .forms) == [.blank, .template])
    }

    @Test func aSignatureOffersOnlyABlankConsentNeverTheFormBuilder() {
        #expect(FormSendCreateDoors.doors(for: .signature) == [.consent])
    }
}
