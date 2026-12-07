//
//  FormItemPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Form items and consent signatures (D188)")
struct FormItemPayloadTests {
    private let link = "8b1f0c2e-3d4a-4b5c-9d6e-7f8091a2b3c4"
    private let question = "00000000-0000-4000-8000-000000000020"

    private func json(_ object: [String: Any]) throws -> Data {
        try JSONSerialization.data(withJSONObject: object)
    }

    private func photo(_ changes: [String: Any] = [:]) -> [String: Any] {
        var object: [String: Any] = [
            "schema": 1, "linkId": link, "questionID": question, "index": 1, "purpose": "progress",
            "contentType": "image/jpeg", "data": Data([0xFF, 0xD8, 0xFF]).base64EncodedString(),
            "submittedAt": "2026-12-06T10:00:00.000Z", "_pad": "00"
        ]
        object.merge(changes) { _, new in new }
        return object
    }

    private func signature(_ changes: [String: Any] = [:]) -> [String: Any] {
        var object: [String: Any] = [
            "schema": 1, "linkId": link, "consentID": "00000000-0000-4000-8000-000000000500", "version": 2,
            "textHash": ConsentTextHash.hash(of: "I agree."), "localeId": "pt-BR", "signedName": "  Rita Souza ",
            "signaturePng": Data([0x89, 0x50, 0x4E, 0x47]).base64EncodedString(),
            "agreedAt": "2026-12-06T10:00:00.000Z", "submittedAt": "2026-12-06T10:00:05.000Z"
        ]
        object.merge(changes) { _, new in new }
        return object
    }

    @Test("A photo reads with its request, place and purpose; a file keeps its name and type")
    func items() throws {
        let read = try FormItemPayload.decode(try json(photo()), isPhoto: true)
        #expect(read.questionID == makeID(20) && read.index == 1 && read.purpose == .progress)
        #expect(read.data == Data([0xFF, 0xD8, 0xFF]) && read.fileName == nil && read.submittedAt != nil)

        let file = try FormItemPayload.decode(
            try json(photo(["contentType": "application/pdf", "fileName": "exams.pdf", "index": 0])), isPhoto: false
        )
        #expect(file.fileName == "exams.pdf" && file.contentType == "application/pdf" && file.purpose == nil)
    }

    @Test("A wrong type, a place past the form's limit, a missing link or another schema is refused")
    func itemRefusals() throws {
        #expect(throws: FormItemPayload.Failure.wrongType) {
            try FormItemPayload.decode(try json(photo(["contentType": "image/png"])), isPhoto: true)
        }
        #expect(throws: FormItemPayload.Failure.wrongType) {
            try FormItemPayload.decode(try json(photo(["contentType": "application/zip"])), isPhoto: false)
        }
        #expect(throws: FormItemPayload.Failure.badIDs) {
            try FormItemPayload.decode(try json(photo(["index": FormRequestRules.maxItemsPerForm])), isPhoto: true)
        }
        #expect(throws: FormItemPayload.Failure.badIDs) {
            try FormItemPayload.decode(try json(photo(["linkId": "nope"])), isPhoto: true)
        }
        #expect(throws: FormItemPayload.Failure.wrongSchema) {
            try FormItemPayload.decode(try json(photo(["schema": 2])), isPhoto: true)
        }
        #expect(throws: FormItemPayload.Failure.noData) {
            try FormItemPayload.decode(try json(photo(["data": ""])), isPhoto: true)
        }
    }

    @Test("A photo above the page's size is not one of ours")
    func itemTooBig() throws {
        let big = Data(count: FormRequestRules.maxPhotoBytes + 1).base64EncodedString()
        #expect(throws: FormItemPayload.Failure.tooBig) {
            try FormItemPayload.decode(try json(photo(["data": big])), isPhoto: true)
        }
    }

    @Test("A signature reads with its version, hash, trimmed name, drawing and optional guardian and selfie")
    func signatures() throws {
        let read = try ConsentSignaturePayload.decode(try json(signature()))
        #expect(read.version == 2 && read.signedName == "Rita Souza" && read.guardian == nil && read.selfieJPEG == nil)
        #expect(read.signature == ConsentSignature(drawing: Data([0x89, 0x50, 0x4E, 0x47]), selfie: nil))

        let minor = try ConsentSignaturePayload.decode(try json(signature([
            "guardian": ["name": "Ana Souza", "relation": "mother"],
            "selfieJpeg": Data([0xFF, 0xD8]).base64EncodedString()
        ])))
        #expect(minor.guardian == ConsentGuardian(name: "Ana Souza", relation: .mother))
        #expect(minor.selfieJPEG == Data([0xFF, 0xD8]))
    }

    @Test("A signature without a name, drawing or well-formed hash, or with an empty guardian, is refused")
    func signatureRefusals() throws {
        let cases: [([String: Any], ConsentSignaturePayload.Failure)] = [
            (["signedName": "   "], .noName),
            (["signaturePng": ""], .noSignature),
            (["textHash": "abc"], .badHash),
            (["guardian": ["name": "", "relation": "father"]], .badGuardian),
            (["version": 0], .badIDs),
            (["schema": 3], .wrongSchema),
            (["selfieJpeg": Data(count: ConsentSignature.maxSelfieBytes + 1).base64EncodedString()], .tooBig)
        ]
        for (change, failure) in cases {
            #expect(throws: failure) { try ConsentSignaturePayload.decode(try json(signature(change))) }
        }
    }

    @Test("A form answer lists the items sent on their own and the authorization; old answers have neither")
    func answerItems() throws {
        let object: [String: Any] = [
            "schema": 1, "linkId": link, "formID": "00000000-0000-4000-8000-000000000001", "version": 1,
            "answers": [] as [Any], "submittedAt": "2026-12-06T10:00:00.000Z",
            "items": [
                ["itemId": "00000000-0000-4000-8000-000000000101", "questionID": question, "kind": "photo"],
                ["itemId": "00000000-0000-4000-8000-000000000102", "questionID": question, "kind": "file"],
                ["itemId": "nope", "questionID": question, "kind": "photo"],
                ["itemId": "00000000-0000-4000-8000-000000000103", "questionID": question, "kind": "video"]
            ],
            "authorization": ["textVersion": "2026-12", "agreedAt": "2026-12-06T09:59:00.000Z"]
        ]
        let read = try FormAnswersPayload.decode(try json(object))
        #expect(read.items.map(\.itemID) == [makeID(101), makeID(102)])
        #expect(read.items.map(\.isPhoto) == [true, false])
        #expect(read.authorization?.textVersion == "2026-12")

        var old = object
        old.removeValue(forKey: "items")
        old.removeValue(forKey: "authorization")
        let plain = try FormAnswersPayload.decode(try json(old))
        #expect(plain.items.isEmpty && plain.authorization == nil)
    }

    @Test("The three new mailbox kinds are read by their raw values")
    func kinds() {
        #expect(MailboxKind(rawValue: "formPhoto") == .formPhoto)
        #expect(MailboxKind(rawValue: "formFile") == .formFile)
        #expect(MailboxKind(rawValue: "consentSignature") == .consentSignature)
    }
}
