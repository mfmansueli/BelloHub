//
//  BookingSyncPackagePlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D184 through the real sync: a booked package gives the client one treatment plan in the vault, its first visit is
/// linked, and later syncs neither add a plan nor undo her changes to it.
@MainActor
@Suite("BookingSyncService package plans")
struct BookingSyncPackagePlanTests {
    private func makePackageBooking() -> IncomingBooking {
        var booking = makeIncomingBooking(id: "bk-pkg", status: .confirmed, minutes: 60)
        booking.package = IncomingBookingPackage(
            serviceId: UUID().uuidString.lowercased(), sessions: 6, intervalWeeks: 3
        )
        return booking
    }

    @Test("A booked package makes one plan, linked to the visit, and a second sync keeps her own changes")
    func onePlan() async throws {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [makePackageBooking()]))
        defer { rig.cleanUp() }
        await rig.start()
        let visit = try #require(await rig.visits(bookingID: "bk-pkg").first)
        let repository = try #require(rig.vault.repository)
        var plans = try await repository.sessionPlans(for: visit.clientID)
        #expect(plans.count == 1)
        var plan = try #require(plans.first)
        #expect(visit.sessionPlanID == plan.id)
        #expect(plan.totalSessions == 6 && plan.intervalWeeks == 3)

        plan.name = "Spring series"
        try await repository.save(plan)
        await rig.syncFromServer()
        plans = try await repository.sessionPlans(for: visit.clientID)
        #expect(plans.map(\.name) == ["Spring series"])
        #expect(await rig.visits(bookingID: "bk-pkg").map(\.sessionPlanID) == [plan.id])
    }
}
