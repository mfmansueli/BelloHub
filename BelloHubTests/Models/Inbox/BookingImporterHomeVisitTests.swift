//
//  BookingImporterHomeVisitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D116: a home visit booked through her link reaches the agenda as a fact on the visit, never an address.
@Suite("BookingImporter home visits")
struct BookingImporterHomeVisitTests {
    @Test("A home visit booked through her link is a home visit in the agenda, and follows the server")
    func mirrorsHomeVisit() throws {
        var booking = makeIncomingBooking(status: .confirmed, minutes: 60)
        booking.atClientHome = true
        let plan = BookingImporter.plan(
            bookings: [booking], appointments: [], clients: [], services: [], now: TestClock.now
        )
        let visit = try #require(plan.appointments.first)
        #expect(visit.isHomeVisit && visit.atClientHome == true)

        booking.atClientHome = false
        let atHerPlace = BookingImporter.apply(booking, to: visit, now: TestClock.now)
        #expect(!atHerPlace.isHomeVisit)
        #expect(atHerPlace.atClientHome == nil, "nil, not false: visits at her place keep their stored shape")
    }

    @Test("A booking without the field decodes as at her place, with it as a home visit")
    func decodesHomeVisit() throws {
        func booking(_ extra: String) throws -> IncomingBooking {
            let json = """
            {"id":"bk-9",\(extra)"status":"confirmed","serviceId":"s","serviceName":"Glow","startsAt":0,
             "endsAt":3600,"client":{"name":"Ana","phone":"+5511900000000"}}
            """
            return try JSONDecoder().decode(IncomingBooking.self, from: Data(json.utf8))
        }
        #expect(try !booking("").atClientHome)
        #expect(try booking("\"atClientHome\":true,").atClientHome)
    }
}
