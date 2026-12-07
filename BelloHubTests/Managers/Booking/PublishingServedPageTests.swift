//
//  PublishingServedPageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D204 (the owner's iPhone 15 Pro, 2026-12-07): her page was online from her other iPhone, and this one said "Your
/// booking page is not online yet". The state now follows the page the server serves.
@Suite("PublishingService: a page put online from her other iPhone")
@MainActor
struct PublishingServedPageTests {
    private let userID = PublishingRig.userID

    @Test("Her page is online from her other iPhone: this one says online, and publishes nothing by itself")
    func followsAnOnlinePage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.setServedPage(ServedPage(inboxKey: nil, acceptingBookings: true, pausedUntil: nil))

        rig.service.start(userID: userID)

        #expect(await Wait.untilMain { rig.service.state == .online })
        #expect(rig.service.state.isLive)
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == userID, "it keeps it current too")
        #expect(await rig.repository.profiles.isEmpty)
    }

    @Test("Her page exists but takes no bookings: this one says paused, until the day she gave")
    func followsAPausedPage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        let until = TestClock.now.addingTimeInterval(86_400)
        await rig.repository.setServedPage(ServedPage(inboxKey: nil, acceptingBookings: false, pausedUntil: until))

        rig.service.start(userID: userID)

        #expect(await Wait.untilMain { rig.service.state == .paused(until: until) })
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == nil)
    }

    @Test("No page on the server: still not online")
    func noPage() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }

        rig.service.start(userID: userID)

        // Proves an absence: the served page would have been read by now.
        try? await Task.sleep(for: .milliseconds(200))
        #expect(rig.service.state == .notOnline)
    }

    @Test("With a key that opens none of her records the page is not followed (D201)")
    func notWithAKeyThatOpensNone() async {
        let rig = PublishingRig()
        defer { rig.cleanUp() }
        await rig.repository.setServedPage(ServedPage(inboxKey: nil, acceptingBookings: true, pausedUntil: nil))
        rig.service.keyOpensNone = { true }

        rig.service.start(userID: userID)

        // Proves an absence: the served page would have been followed by now.
        try? await Task.sleep(for: .milliseconds(200))
        #expect(rig.service.state == .notOnline)
        #expect(rig.defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == nil)
    }
}
