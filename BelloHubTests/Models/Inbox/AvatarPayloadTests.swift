//
//  AvatarPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AvatarPayload")
struct AvatarPayloadTests {
    private func makePayload(_ changes: [String: Any] = [:]) throws -> Data {
        var object: [String: Any] = [
            "schema": 1, "bookingId": "bk-1", "photoJpeg": TestJPEG.make().base64EncodedString(),
            "submittedAt": "2026-12-04T10:00:00.000Z", "_pad": "0000"
        ]
        for (key, value) in changes { object[key] = value }
        return try JSONSerialization.data(withJSONObject: object)
    }

    @Test("Reads the page's payload: the booking, the photo bytes and the time, padding ignored")
    func readsThePage() throws {
        let payload = try AvatarPayload.decode(try makePayload())

        #expect(payload.bookingId == "bk-1")
        #expect(payload.photoJpeg == TestJPEG.make())
        #expect(payload.submittedAt == CallableJSON.parse("2026-12-04T10:00:00.000Z"))
    }

    @Test("Another schema is refused")
    func wrongSchema() throws {
        let data = try makePayload(["schema": 2])
        #expect(throws: AvatarPayload.Failure.wrongSchema) { try AvatarPayload.decode(data) }
    }

    @Test("No booking, no photo, or a photo that is not base64 is refused")
    func missingParts() throws {
        let noBooking = try makePayload(["bookingId": ""])
        let noPhoto = try makePayload(["photoJpeg": ""])
        let notBase64 = try makePayload(["photoJpeg": "not base64 at all!"])
        #expect(throws: AvatarPayload.Failure.noBooking) { try AvatarPayload.decode(noBooking) }
        #expect(throws: AvatarPayload.Failure.noPhoto) { try AvatarPayload.decode(noPhoto) }
        #expect(throws: AvatarPayload.Failure.noPhoto) { try AvatarPayload.decode(notBase64) }
    }

    @Test("A photo over 120 KB is refused")
    func tooBig() throws {
        let big = Data(repeating: 0xFF, count: AvatarPayload.maxPhotoBytes + 1).base64EncodedString()
        let data = try makePayload(["photoJpeg": big])
        #expect(throws: AvatarPayload.Failure.tooBig) { try AvatarPayload.decode(data) }
    }

    @Test("Something that is not a JSON object is refused")
    func notJSON() {
        #expect(throws: AvatarPayload.Failure.notAnObject) { try AvatarPayload.decode(Data("[1]".utf8)) }
    }
}
