//
//  ClientPhotoMarkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Photo and ClientFile from the client")
struct ClientPhotoMarkTests {
    @Test("A photo stored before D188 reads as hers, not from the client; the mark round-trips")
    func photoMark() throws {
        let old = #"{"id":"6E1F0000-0000-4000-8000-000000000001","clientID":"6E1F0000-0000-4000-8000-000000000002","# +
            #""takenAt":10,"kind":"before","visibility":"professionalOnly"}"#
        let photo = try JSONDecoder().decode(Photo.self, from: Data(old.utf8))
        #expect(!photo.fromClient && photo.kind == .before && photo.captureSettings == nil)

        var marked = photo
        marked.fromClient = true
        let back = try JSONDecoder().decode(Photo.self, from: JSONEncoder().encode(marked))
        #expect(back == marked && back.fromClient)
    }

    @Test("A client file round-trips, is sealed in its own vault kind and is listed under its client")
    func clientFile() throws {
        let document = ConsentDocument(
            kind: .file, fileName: "exams.pdf", contentType: "com.adobe.pdf", data: Data([1, 2, 3]), thumbnail: nil
        )
        let file = ClientFile(
            clientID: UUID(), recordID: UUID(), createdAt: TestClock.now, fromClient: true, formResponseID: UUID(),
            label: "Blood test", document: document
        )
        #expect(try JSONDecoder().decode(ClientFile.self, from: JSONEncoder().encode(file)) == file)
        #expect(VaultKind.clientFile.rawValue == "clientFile")
        #expect(ClientFile.kind == .clientFile)
        #expect(ClientFile.sensitiveKeys == ["label", "document"])
        #expect(file.index.ownerID == file.clientID && file.index.statusRaw == "fromClient")
    }
}
