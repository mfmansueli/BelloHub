//
//  AddressPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D236: the plaintext of an `address` envelope, as web/src/app/booking/homeAddress.ts `addressPayload` writes it.
@Suite("AddressPayload")
struct AddressPayloadTests {
    private func data(_ object: [String: Any]) throws -> Data {
        try JSONSerialization.data(withJSONObject: object)
    }

    private func makeJSON(address: [String: Any]? = nil) -> [String: Any] {
        [
            "schema": 1, "bookingId": "bk-1",
            "address": address ?? [
                "country": "br", "street": "  Rua das Flores 120 ", "extra": "apto 42", "area": "", "city": "São Paulo",
                "postal": "01310-100", "directions": "Blue gate"
            ],
            "submittedAt": "2026-12-09T12:00:00.000Z"
        ]
    }

    @Test("Reads the page's payload: trimmed, the country upper-cased, an empty part left out, the time kept")
    func reads() throws {
        let payload = try AddressPayload.decode(data(makeJSON()))
        #expect(payload.bookingId == "bk-1")
        #expect(payload.address.street == "Rua das Flores 120" && payload.address.country == "BR")
        #expect(payload.address.extra == "apto 42" && payload.address.area == nil)
        #expect(payload.address.postal == "01310-100" && payload.address.directions == "Blue gate")
        #expect(payload.address.submittedAt == PayloadInstant.parse("2026-12-09T12:00:00.000Z"))
    }

    @Test("Refuses what is not an address: another schema, no booking, no street or city, no country")
    func refuses() throws {
        var json = makeJSON()
        json["schema"] = 2
        #expect(throws: AddressPayload.Failure.wrongSchema) { try AddressPayload.decode(data(json)) }
        json = makeJSON()
        json["bookingId"] = ""
        #expect(throws: AddressPayload.Failure.noBooking) { try AddressPayload.decode(data(json)) }
        #expect(throws: AddressPayload.Failure.noAddress) {
            try AddressPayload.decode(data(makeJSON(address: ["country": "BR", "street": " ", "city": "SP"])))
        }
        #expect(throws: AddressPayload.Failure.noAddress) {
            try AddressPayload.decode(data(makeJSON(address: ["street": "Rua A", "city": "SP"])))
        }
        #expect(throws: AddressPayload.Failure.notAnObject) { try AddressPayload.decode(Data("[]".utf8)) }
    }

    @Test("Cuts each part at the page's limit and removes direction marks")
    func limits() throws {
        let long = String(repeating: "a", count: 500)
        let payload = try AddressPayload.decode(data(makeJSON(address: [
            "country": "BR", "street": "\u{202E}" + long, "city": long, "directions": long
        ])))
        #expect(payload.address.street.count == AddressPayload.limits.street)
        #expect(!payload.address.street.contains("\u{202E}"))
        #expect(payload.address.city.count == AddressPayload.limits.city)
        #expect(payload.address.directions?.count == AddressPayload.limits.directions)
    }
}
