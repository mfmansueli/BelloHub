//
//  BookingSyncNotificationPrefsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SET-02: her notification choices reach the server through the outbound queue, once per value and session, and a
/// refusal never shows on the request screens.
@MainActor
@Suite("BookingSyncService: notification choices")
struct BookingSyncNotificationPrefsTests {
    private let night = ServerNotificationPrefs(
        newBookings: false, cancellations: true, quietHours: QuietHoursWindow(fromMinutes: 1_320, untilMinutes: 420),
        timeZoneID: "America/Sao_Paulo"
    )

    @Test("The choices are sent once per value, and a change is sent again")
    func sentOncePerValue() async {
        let rig = InboxRig(repository: FakeInboxRepository())
        defer { rig.cleanUp() }
        await rig.start()
        rig.sync.sendNotificationPrefs(night)
        rig.sync.sendNotificationPrefs(night)
        await rig.queue.flushAsync()
        var always = night
        always.quietHours = nil
        always.newBookings = true
        rig.sync.sendNotificationPrefs(always)
        await rig.queue.flushAsync()
        #expect(await rig.repository.writes == [
            "setNotificationPrefs:false:true:1320-420", "setNotificationPrefs:true:true:none"
        ])
    }

    @Test("Nothing is queued before the session starts; a refusal is sent again later and is no request error")
    func perSessionAndRefused() async {
        let rig = InboxRig(repository: FakeInboxRepository())
        defer { rig.cleanUp() }
        rig.sync.sendNotificationPrefs(night)
        #expect(rig.queue.pending.isEmpty)

        await rig.start()
        await rig.repository.setWriteFailure(.rejected)
        rig.sync.sendNotificationPrefs(night)
        await rig.queue.flushAsync()
        #expect(await Wait.untilMain { rig.queue.pending.isEmpty })
        #expect(rig.sync.lastFailure == nil)

        await rig.repository.setWriteFailure(nil)
        rig.sync.sendNotificationPrefs(night)
        await rig.queue.flushAsync()
        #expect(await rig.repository.writes == ["setNotificationPrefs:false:true:1320-420"])
    }
}
