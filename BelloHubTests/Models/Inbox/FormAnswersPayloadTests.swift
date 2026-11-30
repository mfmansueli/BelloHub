//
//  FormAnswersPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormAnswersPayload")
struct FormAnswersPayloadTests {
    private func json(_ object: [String: Any]) throws -> Data {
        try JSONSerialization.data(withJSONObject: object)
    }

    private var page: [String: Any] {
        [
            "schema": 1, "linkId": "8b1f0c2e-3d4a-4b5c-9d6e-7f8091a2b3c4",
            "formID": "00000000-0000-4000-8000-000000000001", "version": 2, "localeId": "pt-BR",
            "answers": [
                ["questionID": "00000000-0000-4000-8000-000000000010",
                 "value": ["choices": ["00000000-0000-4000-8000-000000000012"]]],
                ["questionID": "00000000-0000-4000-8000-000000000040", "value": ["text": "Oi"]],
                ["questionID": "00000000-0000-4000-8000-000000000050", "value": ["number": 3.5]],
            ],
            "submittedAt": "2026-11-30T10:00:00.000Z", "_pad": "000",
        ]
    }

    @Test("Reads the page's payload: lowercase ids, milliseconds, padding")
    func readsThePage() throws {
        let payload = try FormAnswersPayload.decode(try json(page))
        #expect(payload.version == 2)
        #expect(payload.formID == makeID(1))
        #expect(payload.answers == makeAnswers([(10, choices(12)), (40, .text("Oi")), (50, .number(3.5))]))
        #expect(payload.submittedAt != nil)
        #expect(payload.localeID == "pt-BR")
    }

    @Test("Another schema, a missing link or a version below 1 is not a form payload")
    func refusesOthers() throws {
        for change in [("schema", 2 as Any), ("linkId", "nope" as Any), ("version", 0 as Any)] {
            var other = page
            other[change.0] = change.1
            #expect(throws: DecodingError.self) { try FormAnswersPayload.decode(try json(other)) }
        }
    }

    @Test("A health form through a form link names its link instead of a booking")
    func intakeThroughALink() throws {
        let linked: [String: Any] = [
            "schema": 2, "bookingId": "", "linkId": "link-1", "answers": ["medication": false], "isForMinor": false,
        ]
        let payload = try IntakePayload.decode(try json(linked))
        #expect(payload.linkId == "link-1")
        #expect(payload.bookingId.isEmpty)
        var neither = linked
        neither["linkId"] = nil
        #expect(throws: DecodingError.self) { try IntakePayload.decode(try json(neither)) }
    }
}
