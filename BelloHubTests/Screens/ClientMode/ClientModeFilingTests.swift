//
//  ClientModeFilingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientModeFiling")
struct ClientModeFilingTests {
    @Test("A consent signed here keeps the version, the hash, the name, the drawing and the selfie, as in person")
    func consentRecord() throws {
        let form = makeClientModeConsent()
        let record = try #require(ClientModeFiling.consent(
            of: form, clientID: clientModeClientID, state: makeCompleteConsentState(), id: makeID(900), now: formsNow
        ))
        #expect(record.source == .inPerson)
        #expect(record.source.isSignedByClient)
        #expect(record.isSigned && record.signedAt == formsNow)
        #expect(record.consentFormID == form.formID && record.textVersion == 2)
        #expect(record.textHash == form.consent?.hash)
        #expect(record.signedName == "Ana Costa")
        #expect(record.signature?.drawing == tinySignaturePNG)
        #expect(record.signature?.selfie != nil)
        #expect(record.allowsImageUse == nil)
        #expect(record.initials == nil)
    }

    @Test("Nothing is filed while something is missing")
    func incomplete() {
        var state = makeCompleteConsentState()
        state.agrees = false
        #expect(ClientModeFiling.consent(
            of: makeClientModeConsent(), clientID: clientModeClientID, state: state, id: makeID(900), now: formsNow
        ) == nil)
    }

    @Test("Her image-use answer and the initials are kept when the consent asked for them")
    func imageUseAndInitials() throws {
        let form = makeClientModeConsent(
            asksSelfie: false, imageUse: "Photos of my treatment.", pages: [clientModePage], asksInitials: true
        )
        var state = makeCompleteConsentState(selfie: false)
        state.allowsImageUse = true
        state.initialled = [0: formsNow]
        let record = try #require(ClientModeFiling.consent(
            of: form, clientID: clientModeClientID, state: state, id: makeID(900), now: formsNow
        ))
        #expect(record.allowsImageUse == true)
        #expect(record.initials?.count == 1)
        #expect(record.signature?.selfie == nil)
    }

    @Test("A form filed here waits in To review, with no link, its photos from the client and its own source")
    func formFiling() throws {
        let form = makeClientModeForm()
        var answers = ClientModeAnswers()
        let page = PublicForm(form)
        let yesNo = try #require(page.questions.first { $0.id == makeID(822) })
        answers.pick(FormOption.noID, in: yesNo)
        answers.photos[makeID(825)] = [1: clientModePhoto, 0: clientModePhoto]
        answers.signatures[makeID(826)] = ClientModeSignature(name: "Ana Costa", drawing: tinySignaturePNG)
        var next = 950
        let filing = ClientModeFiling.form(
            form, clientID: clientModeClientID, answers: answers, locale: Locale(identifier: "en"), now: formsNow
        ) {
            next += 1
            return makeID(next)
        }
        #expect(filing.response.id == makeID(951))
        #expect(filing.response.linkID == nil)
        #expect(filing.response.reviewedAt == nil)
        #expect(filing.response.sourceItemID == "inPerson.\(makeID(951).uuidString.lowercased())")
        #expect(filing.response.version == 3)
        #expect(filing.photos.count == 2)
        #expect(filing.photos.allSatisfy { $0.photo.fromClient && $0.photo.kind == .before })
        #expect(filing.photos.allSatisfy { $0.photo.recordID == nil })
        #expect(filing.files.isEmpty)
        let signature = filing.response.answers.first { $0.questionID == makeID(826) }
        if case .signature(let answer) = signature?.value {
            #expect(answer.name == "Ana Costa")
        } else {
            Issue.record("The signature step is not in the answer")
        }
    }
}
