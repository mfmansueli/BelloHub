//
//  ConsentCopyChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import PDFKit
import Testing

/// F17 (P8): the signed copy keeps the words of a consent that also asks for image use, says the client's choices
/// and, signed in person, where it was signed; the PDF prints them.
@MainActor
@Suite("ConsentCopy choices (F17)")
struct ConsentCopyChoicesTests {
    private let english = Locale(identifier: "en")
    private let utc = TimeZone(identifier: "UTC") ?? .current

    private var form: CustomForm {
        CustomForm(
            formID: makeID(800), version: 2, title: "Peel consent", createdAt: formsNow, usedAt: formsNow,
            kind: .consent, consent: FormConsentText(
                text: "I agree to the peel.", asksSelfie: false, imageUse: "You may post my before and after."
            )
        )
    }

    private func record(source: ConsentSource = .inPerson, imageUse: Bool? = true) -> ConsentRecord {
        ConsentRecord(
            id: makeID(901), clientID: makeID(500), kind: .treatment, isSigned: true, signedAt: formsNow,
            createdAt: formsNow, label: "Peel consent", source: source, consentFormID: form.formID, textVersion: 2,
            textHash: form.consent?.hash, signedName: "Ana Costa",
            signature: ConsentSignature(drawing: tinySignaturePNG, selfie: nil),
            initials: [ConsentInitial(page: 2, at: formsNow), ConsentInitial(page: 1, at: formsNow)],
            allowsImageUse: imageUse
        )
    }

    @Test("A consent with image use keeps its words: the hash covers them, not the text alone")
    func imageUseWordsShow() throws {
        let copy = try #require(ConsentCopyRules.copy(
            of: record(), form: form, professionalName: "Maria Beauty", locale: english, timeZone: utc
        ))
        #expect(copy.text == "I agree to the peel.")
        #expect(copy.imageUseText == "You may post my before and after.")
        #expect(!copy.imageUseHeading.isEmpty)
    }

    @Test("The choices: image use allowed or not, and the pages initialled in order")
    func choices() {
        let allowed = ConsentCopyRules.choices(of: record(), locale: english)
        let refused = ConsentCopyRules.choices(of: record(imageUse: false), locale: english)
        #expect(allowed.count == 2 && refused.count == 2)
        #expect(allowed[0] != refused[0])
        #expect(allowed[1].contains("1") && allowed[1].contains("2"))
        var plain = record(imageUse: nil)
        plain.initials = nil
        #expect(ConsentCopyRules.choices(of: plain, locale: english).isEmpty)
    }

    @Test("Signed in person says so, in the source and the footer; by link keeps its own")
    func inPerson() throws {
        let here = try #require(ConsentCopyRules.copy(
            of: record(), form: form, professionalName: "Maria Beauty", locale: english, timeZone: utc
        ))
        let link = try #require(ConsentCopyRules.copy(
            of: record(source: .link), form: form, professionalName: "Maria Beauty", locale: english, timeZone: utc
        ))
        #expect(here.source != link.source)
        #expect(here.footer != link.footer && here.footer.contains("Maria Beauty"))
    }

    @Test("The PDF prints the choices and the image-use words")
    func pdfAndPrint() throws {
        let copy = try #require(ConsentCopyRules.copy(
            of: record(), form: form, professionalName: "Maria Beauty", locale: english, timeZone: utc
        ))
        let data = ConsentCopyPDFRenderer().render(copy)
        let text = try #require(PDFDocument(data: data)?.string)
        #expect(text.contains("before and after"))
        #expect(copy.choices.allSatisfy { choice in text.contains(choice.prefix(8)) })
    }
}
