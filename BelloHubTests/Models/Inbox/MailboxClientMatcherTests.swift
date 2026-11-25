//
//  MailboxClientMatcherTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Naming the client of a sealed item: the visit of its booking first, then the booking's phone, then the phone the
/// client typed (exact, or a unique ending when the country code is missing), then, for an older form only, a unique
/// name. Anything unsure is nil.
@Suite("MailboxClientMatcher")
struct MailboxClientMatcherTests {
    private let ana = Client(id: UUID(), name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now)
    private let bia = Client(id: UUID(), name: "Bia Lopes", phoneE164: "+5511977770007", createdAt: TestClock.now)

    private func visit(for client: Client, bookingID: String?, daysFromNow: Int = -1) -> Appointment {
        var visit = makeAppointment(clientID: client.id, daysFromNow: daysFromNow, status: .completed)
        visit.bookingID = bookingID
        return visit
    }

    private func booking(phone: String) -> IncomingBooking {
        makeIncomingBooking(id: "bk-1", phone: phone)
    }

    @Test("The visit of the item's booking names the client and the visit, the newest when the booking has several")
    func byVisit() {
        let older = visit(for: ana, bookingID: "bk-1", daysFromNow: -8)
        let newer = visit(for: ana, bookingID: "bk-1", daysFromNow: -1)
        let match = MailboxClientMatcher.match(
            bookingID: "bk-1", booking: nil, appointments: [older, newer, visit(for: bia, bookingID: "bk-2")],
            clients: [ana, bia]
        )
        #expect(match == MailboxClientMatch(visit: newer))
        #expect(match?.serviceName == newer.serviceName)
    }

    @Test("Without a visit, the booking's phone names her; a request whose phone is no client names nobody")
    func byBookingPhone() {
        #expect(MailboxClientMatcher.match(
            bookingID: "bk-1", booking: booking(phone: "+55 11 97777-0007"), appointments: [], clients: [ana, bia]
        ) == MailboxClientMatch(clientID: bia.id))
        #expect(MailboxClientMatcher.match(
            bookingID: "bk-1", name: "Ana Costa", booking: booking(phone: "+5511900000000"), appointments: [],
            clients: [ana, bia]
        ) == nil, "a booking with no client never falls back to the name")
    }

    @Test("A typed phone matches exactly, or by its ending without the country code when only one client ends so")
    func byTypedPhone() {
        func match(_ phone: String, clients: [Client]) -> MailboxClientMatch? {
            MailboxClientMatcher.match(
                bookingID: "", typedPhone: phone, booking: nil, appointments: [], clients: clients
            )
        }
        #expect(match("+55 (11) 98123-4410", clients: [ana, bia]) == MailboxClientMatch(clientID: ana.id))
        #expect(match("11 98123-4410", clients: [ana, bia]) == MailboxClientMatch(clientID: ana.id))
        #expect(match("4410", clients: [ana, bia]) == nil, "too short to be sure")
        let twin = Client(id: UUID(), name: "Ana Twin", phoneE164: "+351981234410", createdAt: TestClock.now)
        #expect(match("981234410", clients: [ana, twin]) == nil, "two numbers end the same")
        #expect(match("", clients: [ana]) == nil)
    }

    @Test("An older form's name matches only one client, ignoring case and accents; never two")
    func byName() {
        let accented = Client(id: UUID(), name: "Júlia Mendes", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.match(
            bookingID: "gone", name: "julia mendes", booking: nil, appointments: [], clients: [ana, accented]
        ) == MailboxClientMatch(clientID: accented.id))
        let other = Client(id: UUID(), name: "Ana Costa", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.match(
            bookingID: "gone", name: "Ana Costa", booking: nil, appointments: [], clients: [ana, other]
        ) == nil)
    }

    @Test("A visit of a client who is no longer on the phone does not count")
    func visitOfUnknownClient() {
        let stranger = Client(id: UUID(), name: "Gone", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.match(
            bookingID: "bk-1", booking: nil, appointments: [visit(for: stranger, bookingID: "bk-1")], clients: [ana]
        ) == nil)
    }
}
