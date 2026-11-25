//
//  BookingRequestReasonTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("BookingRequestReason")
struct BookingRequestReasonTests {
    @Test("Without a plan needed, the notice follows the server's reason",
          arguments: [(PendingReason?.some(.noShowLimit), BookingRequestReason.noShowLimit),
                      (.some(.newClient), .newClient), (nil, .newClient),
                      (.some(.freeRegistrationsUsed), .heldForPlan)])
    func followsTheServer(reason: PendingReason?, expected: BookingRequestReason) {
        #expect(BookingRequestReason.make(pendingReason: reason, needsPlan: false) == expected)
    }

    @Test("When approving needs the plan, the notice says so whatever the server's reason (D61)",
          arguments: [PendingReason?.some(.freeRegistrationsUsed), .some(.newClient), .some(.noShowLimit), nil])
    func planWins(reason: PendingReason?) {
        #expect(BookingRequestReason.make(pendingReason: reason, needsPlan: true) == .planNeeded)
    }
}
