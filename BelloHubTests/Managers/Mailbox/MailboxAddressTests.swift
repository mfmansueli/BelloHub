//
//  MailboxAddressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D236: the address of a home visit arrives sealed and is filed on the visit of that booking, sealed in the vault; a
/// newer one replaces an older one, the booking inside must be the server's (SEC-03), and a visit not here yet waits.
@MainActor
@Suite("MailboxService home visit address")
struct MailboxAddressTests {
    private func payload(
        bookingID: String = MailboxRig.bookingID, street: String = "Rua das Flores 120", minutesAgo: Double = 30
    ) -> [String: Any] {
        [
            "schema": 1, "bookingId": bookingID,
            "address": [
                "country": "BR", "street": street, "city": "São Paulo", "postal": "01310-100", "area": "Jardins"
            ],
            "submittedAt": ISO8601DateFormatter().string(from: TestClock.now.addingTimeInterval(-minutesAgo * 60))
        ]
    }

    private func visit(in rig: MailboxRig) async throws -> Appointment? {
        try await rig.vaultRepository().linkedAppointments().first { $0.bookingID == MailboxRig.bookingID }
    }

    @Test("Filed on the visit of its booking, sealed, acknowledged; nothing rings")
    func filesOnTheVisit() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let sealed = try rig.keys.seal(payload(), kind: .address, itemId: MailboxRig.itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .address)])
        await rig.start()

        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        let address = try #require(try await visit(in: rig)?.visitAddress)
        #expect(address.street == "Rua das Flores 120" && address.city == "São Paulo" && address.country == "BR")
        #expect(address.lines == ["Rua das Flores 120", "Jardins", "São Paulo 01310-100"])
        #expect(rig.notifier.posts.isEmpty)
        #expect(Appointment.sensitiveKeys.contains("visitAddress"))
    }

    @Test("An older address never replaces a newer one")
    func newerWins() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        var stored = try #require(try await visit(in: rig))
        stored.visitAddress = VisitAddress(
            country: "BR", street: "Avenida Paulista 900", city: "São Paulo",
            submittedAt: TestClock.now.addingTimeInterval(-60)
        )
        try await rig.vaultRepository().save(stored)
        let sealed = try rig.keys.seal(payload(minutesAgo: 120), kind: .address, itemId: MailboxRig.itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .address)])
        await rig.start()

        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        #expect(try await visit(in: rig)?.visitAddress?.street == "Avenida Paulista 900")
    }

    @Test("SEC-03: an address naming another booking than the server's is not filed")
    func otherBooking() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let sealed = try rig.keys.seal(payload(bookingID: "bk-other"), kind: .address, itemId: MailboxRig.itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .address)])
        await rig.start()

        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { mailbox.undecryptable.contains { $0.id == MailboxRig.itemID } })
        #expect(try await visit(in: rig)?.visitAddress == nil)
    }

    @Test("Before its visit is on this iPhone it waits on the server, and is filed once the visit arrives")
    func waitsForTheVisit() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let sealed = try rig.keys.seal(payload(), kind: .address, itemId: MailboxRig.itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .address)])
        await rig.start()
        await rig.mailbox.syncAsync()
        #expect(await !rig.repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)"))
        #expect(rig.mailbox.undecryptable.isEmpty)

        try await rig.addVisit()
        await rig.mailbox.syncAsync()
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        #expect(try await visit(in: rig)?.visitAddress?.street == "Rua das Flores 120")
    }
}
