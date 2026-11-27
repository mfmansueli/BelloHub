//
//  BookingSyncActivityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Booking activity" in Alerts is what clients did through the link: her own changes are marked seen once the server
/// takes them (HOME-INBOX-10).
@MainActor
@Suite("BookingSyncService: booking activity")
struct BookingSyncActivityTests {
    private static let soon = 2

    private func start(with bookings: [IncomingBooking]) async -> InboxRig {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: bookings))
        await rig.start()
        return rig
    }

    @Test("Her own change to a link visit never shows as news in Booking activity")
    func ownChangeIsSeen() async throws {
        let rig = await start(with: [makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: Self.soon)])
        defer { rig.cleanUp() }
        let visit = try #require(await rig.visits(bookingID: "bk-1").first)

        try await rig.appointments.cancel(id: visit.id, by: .professional, policy: .standard, now: TestClock.now)

        #expect(await Wait.untilMain(timeout: .seconds(5)) { rig.sync.snapshot.seenUpdates["bk-1"] != nil })
        #expect(!rig.sync.snapshot.unseenChanges.contains { $0.id == "bk-1" })
    }
}
