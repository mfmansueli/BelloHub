//
//  MailboxClientMatcherTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Naming the client of a sealed item (D82, SEC-03, SEC-04): only her own visit of the item's booking is sure; the
/// booking's phone or an older form's name only makes a client likely, for her to confirm; a data request's typed
/// phone has to be the client's number or the booking's, the same digits, or nobody is named.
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

    @Test("The visit of the item's booking is sure: the client and the visit, the newest when the booking has several")
    func byVisit() {
        let older = visit(for: ana, bookingID: "bk-1", daysFromNow: -8)
        let newer = visit(for: ana, bookingID: "bk-1", daysFromNow: -1)
        let finding = MailboxClientMatcher.find(
            bookingID: "bk-1", booking: nil, appointments: [older, newer, visit(for: bia, bookingID: "bk-2")],
            clients: [ana, bia]
        )
        #expect(finding == MailboxClientFinding(match: MailboxClientMatch(visit: newer)))
        #expect(finding.match?.serviceName == newer.serviceName)
    }

    @Test("Without a visit, the booking's phone only makes a client likely (D82); a phone that is no client, nobody")
    func byBookingPhoneIsLikely() {
        #expect(MailboxClientMatcher.find(
            bookingID: "bk-1", booking: booking(phone: "+55 11 97777-0007"), appointments: [], clients: [ana, bia]
        ) == MailboxClientFinding(likely: MailboxClientMatch(clientID: bia.id)))
        #expect(MailboxClientMatcher.find(
            bookingID: "bk-1", name: "Ana Costa", booking: booking(phone: "+5511900000000"), appointments: [],
            clients: [ana, bia]
        ) == MailboxClientFinding(), "a booking with no client never falls back to the name")
    }

    @Test("SEC-03: an older form's name is never sure; it makes the only client with it likely, never one of two")
    func byNameIsLikely() {
        let accented = Client(id: UUID(), name: "Júlia Mendes", createdAt: TestClock.now)
        let finding = MailboxClientMatcher.find(
            bookingID: "gone", name: "julia mendes", booking: nil, appointments: [], clients: [ana, accented]
        )
        #expect(finding.match == nil)
        #expect(finding.likely == MailboxClientMatch(clientID: accented.id))
        let other = Client(id: UUID(), name: "Ana Costa", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.find(
            bookingID: "gone", name: "Ana Costa", booking: nil, appointments: [], clients: [ana, other]
        ) == MailboxClientFinding())
    }

    @Test("SEC-04: a typed phone alone names nobody, by its digits or by its ending")
    func typedPhoneAloneNamesNobody() {
        for typed in ["+55 (11) 98123-4410", "11 98123-4410", "+5511981234410"] {
            #expect(MailboxClientMatcher.find(
                bookingID: "", typedPhone: typed, booking: nil, appointments: [], clients: [ana, bia]
            ) == MailboxClientFinding(), "\(typed)")
        }
    }

    @Test("SEC-04: a request's typed phone counts only when it is the client's number or the booking's")
    func typedPhoneMustAgree() {
        let ownVisit = visit(for: ana, bookingID: "bk-1")
        func find(_ typed: String, booking: IncomingBooking? = nil) -> MailboxClientFinding {
            MailboxClientMatcher.find(
                bookingID: "bk-1", typedPhone: typed, booking: booking, appointments: [ownVisit], clients: [ana, bia]
            )
        }
        #expect(find("+55 11 98123-4410").match == MailboxClientMatch(visit: ownVisit), "her number on file")
        #expect(find("+5511900000001", booking: booking(phone: "+5511900000001")).match != nil, "the booking's number")
        #expect(find("+5511977770007") == MailboxClientFinding(numberMismatch: true), "another client's number")
        #expect(find("11981234410") == MailboxClientFinding(numberMismatch: true), "never by its ending")
        let likely = MailboxClientMatcher.find(
            bookingID: "bk-1", typedPhone: "+5511999999999", booking: booking(phone: "+5511977770007"),
            appointments: [], clients: [ana, bia]
        )
        #expect(likely == MailboxClientFinding(numberMismatch: true), "a likely client is let go too")
    }

    @Test("D82: her visit of a booking whose phone is unproven and unanswered only makes its client likely")
    func unconfirmedVisitIsLikely() {
        let ownVisit = visit(for: ana, bookingID: "bk-1")
        let finding = MailboxClientMatcher.find(
            bookingID: "bk-1", booking: nil, appointments: [ownVisit], clients: [ana], unconfirmed: true
        )
        #expect(finding == MailboxClientFinding(likely: MailboxClientMatch(visit: ownVisit)))
    }

    @Test("The same phone: the same digits, both present")
    func samePhone() {
        #expect(MailboxClientMatcher.samePhone("+55 (11) 98123-4410", "+5511981234410"))
        #expect(!MailboxClientMatcher.samePhone("11981234410", "+5511981234410"))
        #expect(!MailboxClientMatcher.samePhone("", ""))
        #expect(!MailboxClientMatcher.samePhone("+5511981234410", nil))
    }

    @Test("A visit of a client who is no longer on the phone does not count")
    func visitOfUnknownClient() {
        let stranger = Client(id: UUID(), name: "Gone", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.match(
            bookingID: "bk-1", appointments: [visit(for: stranger, bookingID: "bk-1")], clients: [ana]
        ) == nil)
    }
}
