//
//  BookingCloseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The wire type of `closeBookingByOwner` (JOURNEY-04, wave 5 CL-02) against the schema the backend publishes, so the
/// app side and the server side, built in parallel, agree on the request before either is written.
@Suite("BookingClose")
struct BookingCloseTests {
    private func makeBody(_ close: BookingClose) throws -> Data {
        try CallableJSON.encoder.encode(close)
    }

    @Test("Every outcome she can send is a request the server's schema accepts")
    func everyOutcomeMatchesTheContract() throws {
        for outcome in BookingClose.Outcome.allCases {
            let body = try makeBody(BookingClose(bookingId: "bk-1", outcome: outcome))
            #expect(try ServerContract.violations(of: body, for: "closeBookingByOwner").isEmpty, "\(outcome)")
        }
    }

    @Test("The request carries the booking id and the outcome, and nothing else")
    func carriesOnlyTheIdAndTheOutcome() throws {
        let body = try makeBody(BookingClose(bookingId: "bk-1", outcome: .noShow))
        let object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        #expect(Set(object.keys) == ["bookingId", "outcome"])
        #expect(object["outcome"] as? String == "noShow")
    }

    @Test("The contract refuses an outcome it does not know and any extra field")
    func contractRefusesOtherShapes() throws {
        let unknown = try JSONSerialization.data(withJSONObject: ["bookingId": "bk-1", "outcome": "cancelled"])
        let extra = try JSONSerialization.data(
            withJSONObject: ["bookingId": "bk-1", "outcome": "completed", "note": "anything"]
        )
        #expect(try !ServerContract.violations(of: unknown, for: "closeBookingByOwner").isEmpty)
        #expect(try !ServerContract.violations(of: extra, for: "closeBookingByOwner").isEmpty)
    }

    @Test("Each status the server answers is read")
    func readsEveryAnswer() throws {
        for status in ["completed", "noShow", "confirmed"] {
            let answer = try CallableJSON.decoder.decode(
                BookingClose.Answer.self, from: Data(#"{"status":"\#(status)"}"#.utf8)
            )
            #expect(answer.status.rawValue == status)
        }
    }

    @Test("A close kept in the outbound queue reads back the same")
    func survivesTheQueue() throws {
        let close = BookingClose(bookingId: "bk-1", outcome: .reopened)
        let decoded = try CallableJSON.decoder.decode(BookingClose.self, from: try makeBody(close))
        #expect(decoded == close)
    }
}
