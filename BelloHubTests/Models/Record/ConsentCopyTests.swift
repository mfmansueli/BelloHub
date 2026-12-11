//
//  ConsentCopyTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import PDFKit
import Testing
import UIKit

/// D188 12.4: the signed copy says the words signed, who, when, the text code, the signature and the selfie.
@MainActor
@Suite("ConsentCopy")
struct ConsentCopyTests {
    private let english = Locale(identifier: "en")
    private let utc = TimeZone(identifier: "UTC") ?? .current

    private func signedRecord(form: CustomForm = makeConsentForm()) throws -> ConsentRecord {
        let link = makeConsentLink(form: form)
        return try ConsentLinkFiling.record(
            from: try makeSignaturePayload(form: form, link: link), link: link, form: form, receivedAt: formsNow
        )
    }

    @Test("The copy has the title, version, name, date and time, the agreement, the code, the words and both images")
    func content() throws {
        let form = makeConsentForm()
        let record = try signedRecord(form: form)
        let copy = try #require(ConsentCopyRules.copy(
            of: record, form: form, professionalName: "Maria Beauty", locale: english, timeZone: utc
        ))
        #expect(copy.title == "Microneedling consent")
        #expect(copy.subtitle.contains("1") && copy.subtitle.contains("Maria Beauty"))
        let values = copy.lines.map(\.value)
        #expect(values.contains("Marina Costa"))
        #expect(values.contains(ConsentTextHash.code(of: form.consent?.hash ?? "")))
        #expect(values.contains { $0.contains("17:02") || $0.contains("5:02") }, "the time of signing, in her zone")
        #expect(copy.text == form.consent?.text && copy.signature == tinySignaturePNG && copy.selfie != nil)
        #expect(!copy.agreement.isEmpty)
    }

    @Test("Only the exact words signed are shown: another version's words never stand in")
    func onlyTheSignedWords() throws {
        let record = try signedRecord()
        let edited = makeConsentForm(text: "Edited later", version: 1)
        #expect(ConsentCopyRules.signedText(of: record, in: edited) == nil)
        let copy = ConsentCopyRules.copy(
            of: record, form: edited, professionalName: "Maria", locale: english, timeZone: utc
        )
        #expect(copy?.text == nil && copy?.missingText.isEmpty == false)
        var paper = record
        paper.source = .paper
        let paperCopy = ConsentCopyRules.copy(
            of: paper, form: nil, professionalName: "", locale: english, timeZone: utc
        )
        #expect(paperCopy == nil)
    }

    @Test("The PDF carries the name, the code and the words; a guardian's copy names the guardian")
    func pdf() throws {
        let form = makeConsentForm(text: String(repeating: "I agree to the procedure and its care. ", count: 200))
        var record = try signedRecord(form: form)
        record.guardian = ConsentGuardian(name: "Ana Souza", relation: .mother)
        record.signedName = "Ana Souza"
        let copy = try #require(ConsentCopyRules.copy(
            of: record, form: form, professionalName: "Maria", locale: english, timeZone: utc
        ))
        let data = ConsentCopyPDFRenderer().render(copy)
        let document = try #require(PDFDocument(data: data))
        #expect(document.pageCount >= 2, "the words flow onto pages of their own")
        let words = document.string ?? ""
        #expect(words.contains("Ana Souza") && words.contains("Microneedling consent"))
        #expect(words.contains(ConsentTextHash.code(of: form.consent?.hash ?? "")))
        #expect(words.contains("I agree to the procedure"))
    }

    @Test("The paper's words are dark whatever the iPhone's appearance (dark mode drew white on white)")
    func paperInk() {
        var white: CGFloat = 1, alpha: CGFloat = 0
        ConsentCopyPDFRenderer.ink(.label).getWhite(&white, alpha: &alpha)
        #expect(white < 0.2)
        ConsentCopyPDFRenderer.ink(.secondaryLabel).getWhite(&white, alpha: &alpha)
        #expect(white < 0.5)
        #expect(ConsentCopyPDFRenderer.paperTraits.preferredContentSizeCategory == .large)
    }

    @Test("Her name is isolated in the version line and the footer, so an Arabic sentence keeps its order")
    func nameIsolated() throws {
        let form = makeConsentForm()
        let copy = try #require(ConsentCopyRules.copy(
            of: try signedRecord(form: form), form: form, professionalName: "Maria", locale: english, timeZone: utc
        ))
        #expect(copy.footer.contains(BidiIsolate.wrap("Maria")))
        #expect(copy.subtitle.contains(BidiIsolate.wrap("Maria")))
    }
}
