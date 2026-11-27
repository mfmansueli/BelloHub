//
//  InboxSnapshotOffersTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// HOME-05: the holds she made are kept in the inbox snapshot with their one-time keys until they expire.
@Suite("InboxSnapshot offers")
struct InboxSnapshotOffersTests {
    private func makeOffer(
        _ kind: HeldOffer.Kind = .waitlist, target: String = "a", key: String = "k1", hours: Double = 3
    ) -> HeldOffer {
        HeldOffer(
            kind: kind, targetID: target, holdKey: key, startsAt: TestClock.now.addingTimeInterval(86_400),
            expiresAt: TestClock.now.addingTimeInterval(hours * 3_600), serviceName: "Glow"
        )
    }

    @Test("A new hold for the same person replaces the old one, and expired holds are dropped")
    func keepReplaces() {
        var snapshot = InboxSnapshot()
        snapshot.keep(makeOffer(key: "k1"), now: TestClock.now)
        snapshot.keep(makeOffer(target: "b", key: "old", hours: -1), now: TestClock.now.addingTimeInterval(-7_200))
        snapshot.keep(makeOffer(key: "k2"), now: TestClock.now)
        #expect(snapshot.offers.map(\.holdKey) == ["k2"])
        #expect(snapshot.liveOffer(.waitlist, targetID: "a", now: TestClock.now)?.holdKey == "k2")
        #expect(snapshot.liveOffer(.suggestion, targetID: "a", now: TestClock.now) == nil, "kinds stay apart")
    }

    @Test("A hold is live until it expires")
    func liveUntilExpiry() {
        var snapshot = InboxSnapshot()
        let offer = makeOffer()
        snapshot.keep(offer, now: TestClock.now)
        #expect(snapshot.liveOffer(.waitlist, targetID: "a", now: offer.expiresAt.addingTimeInterval(-1)) != nil)
        #expect(snapshot.liveOffer(.waitlist, targetID: "a", now: offer.expiresAt) == nil)
        snapshot.dropExpiredOffers(now: offer.expiresAt)
        #expect(snapshot.offers.isEmpty)
    }

    @Test("A cache written before offers existed still opens")
    func oldCacheDecodes() throws {
        let old = #"{"bookings":[],"rescheduleRequests":[],"waitlist":[],"seenUpdates":{"bk-1":0}}"#
        let snapshot = try JSONDecoder().decode(InboxSnapshot.self, from: Data(old.utf8))
        #expect(snapshot.offers.isEmpty && snapshot.seenUpdates["bk-1"] != nil)
    }

    @Test("Offers survive a round trip through the cache")
    func roundTrip() throws {
        var snapshot = InboxSnapshot()
        snapshot.keep(makeOffer(.suggestion, target: "bk-1"), now: TestClock.now)
        let decoded = try JSONDecoder().decode(InboxSnapshot.self, from: JSONEncoder().encode(snapshot))
        #expect(decoded == snapshot)
    }
}
