//
//  UnprovenBookingsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D82 (SEC-05): a link booking whose phone nobody proved only looks like the client with that number until she says
/// so; nothing is asked for a proven phone, a phone that made a new client, a request, or once she answered.
@Suite("UnprovenBookings")
struct UnprovenBookingsTests {
    private let ana = Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.days(-90))

    private func booking(
        id: String = "bk-1", status: IncomingBookingStatus = .confirmed, unproven: Bool = true,
        phone: String = "+5511981234410"
    ) -> IncomingBooking {
        var booking = makeIncomingBooking(id: id, status: status, clientName: "Someone", phone: phone)
        booking.phoneUnproven = unproven
        return booking
    }

    @Test("An unproven booking on a client she had before asks whose it is, with what was typed")
    func asksForAnOlderClient() throws {
        let questions = UnprovenBookings.questions(
            bookings: [booking()], answered: [], clients: [ana], now: TestClock.now
        )
        let question = try #require(questions.first)
        #expect(questions.count == 1)
        #expect(question.id == "bk-1" && question.clientID == ana.id && question.clientName == "Ana Costa")
        #expect(question.typedName == "Someone")
    }

    @Test("Nothing to ask: a proven phone, an answered booking, a request, or a phone that made a new client")
    func asksNothing() {
        let fresh = Client(name: "Someone", phoneE164: "+5511900000001", createdAt: TestClock.now)
        let cases: [([IncomingBooking], Set<String>)] = [
            ([booking(unproven: false)], []),
            ([booking()], ["bk-1"]),
            ([booking(status: .pendingApproval)], []),
            ([booking(phone: "+5511900000001")], [])
        ]
        for (bookings, answered) in cases {
            #expect(UnprovenBookings.questions(
                bookings: bookings, answered: answered, clients: [ana, fresh], now: TestClock.now
            ).isEmpty)
        }
        #expect(UnprovenBookings.isUnconfirmed(booking(), answered: []))
        #expect(!UnprovenBookings.isUnconfirmed(booking(), answered: ["bk-1"]))
        #expect(!UnprovenBookings.isUnconfirmed(nil, answered: []))
    }

    @Test("The question is about the client the importer put the visit on: the same text, and no other number")
    func sameClientAsTheImporter() {
        let spaced = Client(name: "Spaced", phoneE164: "+55 11 98123-4410", createdAt: TestClock.days(-200))
        func asked(_ clients: [Client]) -> [UUID] {
            UnprovenBookings.questions(bookings: [booking()], answered: [], clients: clients, now: TestClock.now)
                .map(\.clientID)
        }
        #expect(asked([spaced, ana]) == [ana.id])
        #expect(asked([spaced]).isEmpty, "the importer made a new client")
    }

    @Test("Somebody else becomes a new client from the page, as a booking from the link")
    func newClientFromThePage() {
        let client = UnprovenBookings.newClient(for: booking())
        #expect(client.name == "Someone" && client.phoneE164 == "+5511981234410")
        #expect(client.source == .bookingLink)
    }
}
