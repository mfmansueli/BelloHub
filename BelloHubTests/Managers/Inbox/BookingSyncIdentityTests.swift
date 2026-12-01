//
//  BookingSyncIdentityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D82 (SEC-05): her answer to "Is this {client}?" for a booking from an unproven phone.
@MainActor
@Suite("BookingSyncService identity")
struct BookingSyncIdentityTests {
    private func start(clientNamed name: String) async throws -> (InboxRig, Client) {
        var booking = makeIncomingBooking(id: "bk-1", status: .confirmed, clientName: "Someone")
        booking.phoneUnproven = true
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking]))
        let ana = Client(name: name, phoneE164: booking.client.phone, createdAt: TestClock.days(-90))
        try await rig.vault.repository?.save(ana)
        await rig.start()
        return (rig, ana)
    }

    @Test("Until she answers, the visit is on the client with that number; Yes keeps it there and asks no more")
    func yesKeepsIt() async throws {
        let (rig, ana) = try await start(clientNamed: "Ana Costa")
        defer { rig.cleanUp() }
        #expect(await rig.visits(bookingID: "bk-1").map(\.clientID) == [ana.id])
        let snapshot = rig.sync.snapshot
        #expect(UnprovenBookings.isUnconfirmed(snapshot.booking(id: "bk-1"), answered: snapshot.identityAnswered))

        rig.sync.confirmIdentity(bookingID: "bk-1")

        #expect(rig.sync.snapshot.identityAnswered == ["bk-1"])
        #expect(await rig.visits(bookingID: "bk-1").map(\.clientID) == [ana.id])
    }

    @Test("Somebody else: a new client from the page takes the visit, and the next sync leaves it there")
    func somebodyElseMovesTheVisit() async throws {
        let (rig, ana) = try await start(clientNamed: "Ana Costa")
        defer { rig.cleanUp() }

        try await rig.sync.keepApart(bookingID: "bk-1")
        await rig.syncFromServer()

        let clients = try await rig.vault.repository?.allClients() ?? []
        let someone = try #require(clients.first { $0.name == "Someone" })
        #expect(someone.id != ana.id && someone.source == .bookingLink)
        #expect(await rig.visits(bookingID: "bk-1").map(\.clientID) == [someone.id])
        #expect(rig.sync.snapshot.identityAnswered == ["bk-1"])
    }
}
