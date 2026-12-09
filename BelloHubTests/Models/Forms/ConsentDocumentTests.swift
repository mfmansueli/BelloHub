//
//  ConsentDocumentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

// D227, D228: a consent as her own document, her image-use words, initials, and what makes a new version.

private let pageA = ConsentAttachmentPage(sha256: String(repeating: "a", count: 64), width: 1240, height: 1600,
                                          byteCount: 1000)
private let pageB = ConsentAttachmentPage(sha256: String(repeating: "b", count: 64), width: 1240, height: 1600,
                                          byteCount: 2000)

private func makeDocumentConsent(
    imageUse: String? = "Photos of my treatment.", pages: [ConsentAttachmentPage] = [pageA, pageB],
    asksInitials: Bool = true, asksSelfie: Bool = false, usedAt: Date? = formsNow
) -> CustomForm {
    CustomForm(
        formID: makeID(800), version: 1, title: "Peel consent", createdAt: formsNow, usedAt: usedAt, kind: .consent,
        consent: FormConsentText(
            text: "", asksSelfie: asksSelfie, imageUse: imageUse,
            attachment: ConsentAttachment(fileName: "termo-peeling.pdf", pages: pages), asksInitials: asksInitials
        )
    )
}

@Suite("Consent document (D227, D228)")
struct ConsentDocumentTests {
    @Test("The signed hash is the server's: the text alone as before, else text, image use and pages joined")
    func signedHash() {
        // The same vector is pinned in firebase/functions/test/unit/formLinks.test.ts (consentContentHash).
        let hash = ConsentTextHash.signed(
            text: "Words.", imageUse: "Photos of my treatment.", pageHashes: [pageA.sha256, pageB.sha256]
        )
        #expect(hash == "37df5d33fa915a32bb954ac97bc929667d84435642905c73f6c2840bccd505a1")
        let alone = ConsentTextHash.signed(text: "Words.", imageUse: nil, pageHashes: [])
        #expect(alone == ConsentTextHash.hash(of: "Words."))
        let words = FormConsentText(text: "Words.", imageUse: "Photos of my treatment.",
                                    attachment: ConsentAttachment(fileName: "a.pdf", pages: [pageA, pageB]))
        #expect(words.hash == hash && words.isIntact)
    }

    @Test("Initials ride only on a document; empty image-use words ask nothing; a document alone is not empty")
    func shape() {
        #expect(!FormConsentText(text: "Words.", asksInitials: true).asksInitials)
        #expect(FormConsentText(text: "Words.", imageUse: "  \n").imageUse == nil)
        let document = makeDocumentConsent().consent
        #expect(document?.isEmpty == false && document?.asksInitials == true && document?.text.isEmpty == true)
        #expect(FormConsentText(text: " ").isEmpty)
    }

    @Test("A consent stored before D227 reads with no image use, no document and nothing asked again")
    func oldShape() throws {
        let json = #"{"text":"Words.","hash":"\#(ConsentTextHash.hash(of: "Words."))","asksSelfie":true}"#
        let decoded = try JSONDecoder().decode(FormConsentText.self, from: Data(json.utf8))
        #expect(decoded == FormConsentText(text: "Words.", asksSelfie: true) && decoded.isIntact)
        let stored = try #require(makeDocumentConsent().consent)
        let again = try JSONDecoder().decode(FormConsentText.self, from: JSONEncoder().encode(stored))
        #expect(again == stored)
    }

    @Test("A sent consent: selfie and initials change in place; new pages or image-use words save the next version")
    func versions() {
        let sent = makeDocumentConsent()
        let later = formsNow.addingTimeInterval(60)
        var switches = sent
        switches.consent?.asksSelfie = true
        switches.consent?.asksInitials = false
        let inPlace = CustomFormRules.edited(sent, to: switches, now: later)
        #expect(inPlace.version == 1 && inPlace.consent?.asksSelfie == true)
        #expect(inPlace.consent?.asksInitials == false)
        #expect(!CustomFormRules.editCreatesVersion(sent, to: switches))
        #expect(CustomFormRules.differs(switches, from: sent))
        #expect(CustomFormRules.merged(inPlace, over: sent) == inPlace, "a used version takes a choice not signed")

        let otherPages = makeDocumentConsent(pages: [pageB, pageA])
        #expect(CustomFormRules.editCreatesVersion(sent, to: otherPages))
        #expect(CustomFormRules.edited(sent, to: otherPages, now: later).version == 2)
        let otherWords = makeDocumentConsent(imageUse: "Photos on her page and her ads.")
        #expect(CustomFormRules.edited(sent, to: otherWords, now: later).version == 2)
        #expect(CustomFormRules.merged(otherWords, over: sent) == nil, "a used version keeps what was signed")
    }

    @Test("Saving keeps the document, the image use and every choice")
    func cleaning() {
        var form = makeDocumentConsent(usedAt: nil)
        form.consent?.asksSignedAgain = true
        #expect(CustomFormRules.cleaned(form).consent == form.consent)
        #expect(CustomFormRules.saveIssues(form).isEmpty)
        let tooMany = String(repeating: "a", count: FormConsentText.maxImageUseCharacters + 1)
        let long = makeDocumentConsent(imageUse: tooMany)
        #expect(CustomFormRules.saveIssues(long) == [.consentTooLong])
    }

    @Test("The published consent carries the pages by hash and size, initials only with them, and fits the schema")
    func published() throws {
        let document = try #require(PublicConsent(makeDocumentConsent()))
        #expect(document.text.isEmpty && document.asksInitials == true)
        #expect(document.imageUse == "Photos of my treatment.")
        #expect(document.document?.pages.map(\.sha256) == [pageA.sha256, pageB.sha256])
        #expect(document.document?.fileName == "termo-peeling.pdf")
        let words = try #require(PublicConsent(makeConsentForm()))
        #expect(words.asksInitials == nil && words.document == nil && words.imageUse == nil)
        let encoded = try JSONSerialization.jsonObject(with: JSONEncoder().encode(words)) as? [String: Any]
        #expect(encoded?.keys.contains("document") == false && encoded?.keys.contains("asksInitials") == false)
    }

    @Test("Pages: drawn to 1600 px on the long side, never enlarged; at most 10; four to a call; the name shortened")
    func pageRules() {
        #expect(ConsentPageRules.pixelSize(for: CGSize(width: 2480, height: 3508)) == CGSize(width: 1131, height: 1600))
        #expect(ConsentPageRules.pixelSize(for: CGSize(width: 800, height: 600)) == CGSize(width: 800, height: 600))
        #expect(ConsentPageRules.accepts(pageCount: 10) && !ConsentPageRules.accepts(pageCount: 11))
        #expect(!ConsentPageRules.accepts(pageCount: 0))
        #expect(ConsentPageRules.batches(Array(1...10)) == [[1, 2, 3, 4], [5, 6, 7, 8], [9, 10]])
        #expect(ConsentPageRules.publishedFileName("  ") == nil)
        #expect(ConsentPageRules.publishedFileName(String(repeating: "x", count: 200))?.count == 120)
    }

    @Test("A page is named by the hash of its bytes, and its id comes from that hash")
    func pageImage() {
        let page = ConsentPageImage(data: Data([0xFF, 0xD8, 0xFF, 0xD9]))
        #expect(ConsentTextHash.isWellFormed(page.sha256))
        #expect(page.id == ConsentPageImage(data: Data([0xFF, 0xD8, 0xFF, 0xD9])).id)
        #expect(page.id != ConsentPageImage(data: Data([0xFF, 0xD8, 0xFF, 0xD8, 0xD9])).id)
        let digits = page.id.uuidString.lowercased().replacingOccurrences(of: "-", with: "")
        #expect(digits == String(page.sha256.prefix(32)))
    }
}

@Suite("Consent signature with initials and image use (D227)")
struct ConsentSignatureDocumentTests {
    private let form = makeDocumentConsent()

    @Test("The page's initials and image-use answer are read, in page order, and filed sealed in her record")
    func filed() throws {
        let link = makeConsentLink(form: form)
        let payload = try makeSignaturePayload(form: form, link: link, changes: [
            "initials": [["page": 1, "at": "2026-12-10T17:01:10.000Z"], ["page": 0, "at": "2026-12-10T17:01:00.000Z"]],
            "imageUse": true
        ])
        #expect(payload.initials.map(\.page) == [0, 1] && payload.imageUse == true)
        let record = try ConsentLinkFiling.record(from: payload, link: link, form: form, receivedAt: formsNow)
        #expect(record.initials?.map(\.page) == [0, 1] && record.allowsImageUse == true)
        #expect(ConsentRecord.sensitiveKeys.isSuperset(of: ["initials", "allowsImageUse"]))
    }

    @Test("Without the tick the answer is no; a consent of words alone keeps neither")
    func absent() throws {
        let link = makeConsentLink(form: form)
        let unticked = try makeSignaturePayload(form: form, link: link, changes: ["imageUse": false])
        let record = try ConsentLinkFiling.record(from: unticked, link: link, form: form, receivedAt: formsNow)
        #expect(record.allowsImageUse == false && record.initials == [])
        let plain = try ConsentLinkFiling.record(
            from: try makeSignaturePayload(), link: makeConsentLink(), form: makeConsentForm(), receivedAt: formsNow
        )
        #expect(plain.initials == nil && plain.allowsImageUse == nil)
    }

    @Test("Initials that are not a page's, twice the same page, or without a time are not a signature")
    func badInitials() {
        let link = makeConsentLink(form: form)
        for bad: Any in [
            [["page": 10, "at": "2026-12-10T17:01:00.000Z"]],
            [["page": 0, "at": "2026-12-10T17:01:00.000Z"], ["page": 0, "at": "2026-12-10T17:01:00.000Z"]],
            [["page": 0]],
            "page 0"
        ] {
            #expect(throws: ConsentSignaturePayload.Failure.badInitials) {
                try makeSignaturePayload(form: form, link: link, changes: ["initials": bad])
            }
        }
    }

    @Test("A record with initials and the image-use answer round-trips through Codable")
    func codable() throws {
        let record = ConsentRecord(
            id: makeID(1), clientID: makeID(2), kind: .treatment, isSigned: true, signedAt: formsNow,
            createdAt: formsNow, source: .link, initials: [ConsentInitial(page: 0, at: formsNow)], allowsImageUse: false
        )
        #expect(try JSONDecoder().decode(ConsentRecord.self, from: JSONEncoder().encode(record)) == record)
    }
}
