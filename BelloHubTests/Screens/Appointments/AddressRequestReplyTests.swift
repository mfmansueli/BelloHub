//
//  AddressRequestReplyTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AddressRequestReply")
struct AddressRequestReplyTests {
    private let now = TestClock.now

    private func makeVisit(hoursFromNow: Double, status: AppointmentStatus = .confirmed, home: Bool?) -> Appointment {
        let start = now.addingTimeInterval(hoursFromNow * 3600)
        var visit = Appointment(clientID: UUID(), serviceName: "Glow", startsAt: start,
                                endsAt: start.addingTimeInterval(3600), status: status, createdAt: now)
        visit.atClientHome = home
        return visit
    }

    @Test("Only a home visit still ahead gets it, in the business language, with the visit's words")
    func onlyForHomeVisitsAhead() throws {
        let reply = try #require(AddressRequestReply.reply(for: makeVisit(hoursFromNow: 24, home: true),
                                                           in: .en, now: now))
        #expect(reply.title == "Ask for the address")
        for word in ["{name}", "{service}", "{date}", "{time}"] { #expect(reply.text.contains(word)) }
        #expect(reply.builtInKey == AddressRequestReply.key && reply.builtIn == nil)
        #expect(AddressRequestReply.reply(for: makeVisit(hoursFromNow: 24, home: true), in: .ptBR, now: now)?
            .title == "Pedir o endereço")

        #expect(AddressRequestReply.reply(for: makeVisit(hoursFromNow: 24, home: nil), in: .en, now: now) == nil)
        #expect(AddressRequestReply.reply(for: makeVisit(hoursFromNow: -3, home: true), in: .en, now: now) == nil)
        #expect(AddressRequestReply.reply(
            for: makeVisit(hoursFromNow: 24, status: .cancelled, home: true), in: .en, now: now
        ) == nil)
    }

    @Test("D236: once the client sent her address from the page, there is nothing to ask")
    func notOnceTheAddressArrived() {
        var visit = makeVisit(hoursFromNow: 24, home: true)
        visit.visitAddress = VisitAddress(country: "BR", street: "Rua das Flores 120", city: "São Paulo")
        #expect(AddressRequestReply.reply(for: visit, in: .en, now: now) == nil)
    }

    @Test("Its id never collides with a built-in reply")
    func distinctID() {
        #expect(!BuiltInQuickReply.allCases.map(\.id).contains(AddressRequestReply.id))
    }
}
