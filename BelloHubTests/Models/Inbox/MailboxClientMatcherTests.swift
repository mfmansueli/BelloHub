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

    private func find(
        bookingID: String, typedPhone: String? = nil, name: String? = nil, booking: IncomingBooking?,
        appointments: [Appointment], clients: [Client], unconfirmed: Bool = false
    ) -> MailboxClientFinding {
        MailboxClientMatcher.find(
            bookingID: bookingID, typedPhone: typedPhone, name: name, booking: booking, appointments: appointments,
            clients: clients, phones: .app, unconfirmed: unconfirmed
        )
    }

    private func booking(phone: String) -> IncomingBooking {
        makeIncomingBooking(id: "bk-1", phone: phone)
    }

    @Test("The visit of the item's booking is sure: the client and the visit, the newest when the booking has several")
    func byVisit() {
        let older = visit(for: ana, bookingID: "bk-1", daysFromNow: -8)
        let newer = visit(for: ana, bookingID: "bk-1", daysFromNow: -1)
        let finding = find(
            bookingID: "bk-1", booking: nil, appointments: [older, newer, visit(for: bia, bookingID: "bk-2")],
            clients: [ana, bia]
        )
        #expect(finding == MailboxClientFinding(match: MailboxClientMatch(visit: newer)))
        #expect(finding.match?.serviceName == newer.serviceName)
    }

    @Test("Without a visit, the booking's phone only makes a client likely (D82); a phone that is no client, nobody")
    func byBookingPhoneIsLikely() {
        #expect(find(
            bookingID: "bk-1", booking: booking(phone: "+55 11 97777-0007"), appointments: [], clients: [ana, bia]
        ) == MailboxClientFinding(likely: MailboxClientMatch(clientID: bia.id)))
        #expect(find(
            bookingID: "bk-1", name: "Ana Costa", booking: booking(phone: "+5511900000000"), appointments: [],
            clients: [ana, bia]
        ) == MailboxClientFinding(), "a booking with no client never falls back to the name")
    }

    @Test("SEC-03: an older form's name is never sure; it makes the only client with it likely, never one of two")
    func byNameIsLikely() {
        let accented = Client(id: UUID(), name: "Júlia Mendes", createdAt: TestClock.now)
        let finding = find(
            bookingID: "gone", name: "julia mendes", booking: nil, appointments: [], clients: [ana, accented]
        )
        #expect(finding.match == nil)
        #expect(finding.likely == MailboxClientMatch(clientID: accented.id))
        let other = Client(id: UUID(), name: "Ana Costa", createdAt: TestClock.now)
        #expect(find(
            bookingID: "gone", name: "Ana Costa", booking: nil, appointments: [], clients: [ana, other]
        ) == MailboxClientFinding())
    }

    @Test("SEC-04: a typed phone alone names nobody, by its digits or by its ending")
    func typedPhoneAloneNamesNobody() {
        for typed in ["+55 (11) 98123-4410", "11 98123-4410", "+5511981234410"] {
            #expect(find(
                bookingID: "", typedPhone: typed, booking: nil, appointments: [], clients: [ana, bia]
            ) == MailboxClientFinding(), "\(typed)")
        }
    }

    @Test("SEC-04: a request's typed phone counts only when it is the client's number or the booking's")
    func typedPhoneMustAgree() {
        let ownVisit = visit(for: ana, bookingID: "bk-1")
        func asked(_ typed: String, booking: IncomingBooking? = nil) -> MailboxClientFinding {
            find(
                bookingID: "bk-1", typedPhone: typed, booking: booking, appointments: [ownVisit], clients: [ana, bia]
            )
        }
        #expect(asked("+55 11 98123-4410").match == MailboxClientMatch(visit: ownVisit), "her number on file")
        #expect(asked("+5511900000001", booking: booking(phone: "+5511900000001")).match != nil, "the booking's number")
        #expect(asked("+5511977770007") == MailboxClientFinding(numberMismatch: true), "another client's number")
        #expect(asked("11981234410") == MailboxClientFinding(numberMismatch: true), "never by its ending")
        let likely = find(
            bookingID: "bk-1", typedPhone: "+5511999999999", booking: booking(phone: "+5511977770007"),
            appointments: [], clients: [ana, bia]
        )
        #expect(likely == MailboxClientFinding(numberMismatch: true), "a likely client is let go too")
    }

    @Test("D82: her visit of a booking whose phone is unproven and unanswered only makes its client likely")
    func unconfirmedVisitIsLikely() {
        let ownVisit = visit(for: ana, bookingID: "bk-1")
        let finding = find(
            bookingID: "bk-1", booking: nil, appointments: [ownVisit], clients: [ana], unconfirmed: true
        )
        #expect(finding == MailboxClientFinding(likely: MailboxClientMatch(visit: ownVisit)))
    }

    @Test("An unproven booking that made its own client: that client is sure, since no question is ever asked of it")
    func unconfirmedBookingOfItsOwnNewClientIsSure() {
        let booked = makeIncomingBooking(id: "bk-1", status: .confirmed)
        let newClient = Client(id: UUID(), name: "Ana Costa", phoneE164: "+5511981234410", createdAt: booked.createdAt)
        let earlier = booked.createdAt.addingTimeInterval(-60)
        let before = Client(id: UUID(), name: "Ana Costa", phoneE164: "+5511981234410", createdAt: earlier)
        let made = visit(for: newClient, bookingID: "bk-1")
        let found = find(
            bookingID: "bk-1", booking: booked, appointments: [made], clients: [newClient], unconfirmed: true
        )
        #expect(found.match == MailboxClientMatch(visit: made))
        let onHers = visit(for: before, bookingID: "bk-1")
        let asked = find(
            bookingID: "bk-1", booking: booked, appointments: [onHers], clients: [before], unconfirmed: true
        )
        #expect(asked.match == nil, "a client she had before waits for her answer")
        #expect(asked.likely == MailboxClientMatch(visit: onHers))
    }

    @Test("D157: a typed phone with no plus, or with other words, agrees with nothing", arguments: [
        "5511981234410", "11 98123-4410", "0055 11 98123-4410", "+55 11 98123-4410 ext", "+55 11 98123-4410 ramal 9",
        "call +55 11 98123-4410", "+5511981234410,9", "+55 11 98123-4410 / +55 11 97777-0007", ""
    ])
    func noWholeNumber(typed: String) {
        let ownVisit = visit(for: ana, bookingID: "bk-1")
        #expect(find(
            bookingID: "bk-1", typedPhone: typed, booking: booking(phone: "+5511981234410"),
            appointments: [ownVisit], clients: [ana, bia]
        ) == MailboxClientFinding(numberMismatch: true))
    }

    @Test("An old client's odd number still finds her: the importer put the booking on her by the same text")
    func oddStoredNumber() {
        let odd = Client(id: UUID(), name: "Odd", phoneE164: "11 98123", createdAt: TestClock.now)
        #expect(find(
            bookingID: "bk-1", booking: booking(phone: " 11 98123"), appointments: [], clients: [ana, odd]
        ) == MailboxClientFinding(likely: MailboxClientMatch(clientID: odd.id)))
    }

    @Test("Two clients with the booking's phone: nobody is likely")
    func sharedPhone() {
        let sister = Client(id: UUID(), name: "Bea", phoneE164: "+5511981234410", createdAt: TestClock.now)
        #expect(find(
            bookingID: "bk-1", booking: booking(phone: "+5511981234410"), appointments: [], clients: [ana, sister]
        ) == MailboxClientFinding())
    }

    @Test("A visit of a client who is no longer on the phone does not count")
    func visitOfUnknownClient() {
        let stranger = Client(id: UUID(), name: "Gone", createdAt: TestClock.now)
        #expect(MailboxClientMatcher.match(
            bookingID: "bk-1", appointments: [visit(for: stranger, bookingID: "bk-1")], clients: [ana]
        ) == nil)
    }
}
