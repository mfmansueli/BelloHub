//
//  MailboxAlertTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// When the mailbox rings on the iPhone: a data request rings like a check-in (HOME-03), and once the server rings for
/// new items (D67, HOME-02) the app's own alert stays quiet, so one item never rings twice.
@MainActor
@Suite("MailboxService alerts", .serialized)
struct MailboxAlertTests {
    @Test("Once a push showed the server's alert, a check-in waits in the inbox without a second ring (D67)")
    func checkinAfterServerAlert() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        await rig.start()
        rig.mailbox.serverDidAlert()
        await rig.repository.setMailbox([MailboxRig.item(try sealedCheckin(rig), kind: .checkin, id: "ck-1")])

        await rig.mailbox.syncAsync()

        #expect(rig.mailbox.messages.map(\.id) == ["ck-1"])
        #expect(rig.notifier.posts.isEmpty)
    }

    @Test("A server alert still in Notification Center: no second ring, and later items stay quiet too (D67)")
    func checkinWhoseServerAlertIsShown() async throws {
        let rig = try await MailboxRig.make(delivered: ["ck-1"])
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([MailboxRig.item(try sealedCheckin(rig), kind: .checkin, id: "ck-1")])

        await rig.start()

        #expect(rig.mailbox.messages.map(\.id) == ["ck-1"])
        #expect(rig.notifier.posts.isEmpty)
        // Learned for the session and the next one: the server rings for every new item.
        rig.mailbox.stopListening()
        rig.mailbox.startListening(userId: InboxRig.userID)
        await Wait.untilMain(timeout: .seconds(10)) { !rig.mailbox.messages.isEmpty }
        #expect(rig.notifier.posts.isEmpty)
    }

    @Test("A data request rings once with the event only and its tap opens its card (HOME-03)")
    func dataRequestRings() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = ["request": "delete", "name": "Ana", "phone": "+5511981234410"]
        await rig.repository.setMailbox([MailboxRig.item(
            try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1"), kind: .datarequest, id: "dr-1"
        )])

        await rig.start()

        let post = try #require(rig.notifier.posts.first)
        #expect(rig.notifier.posts.count == 1)
        #expect(post.title == "Data request received")
        #expect(!post.body.contains("Ana") && !post.body.contains("delet"), "no name, not which request")
        #expect(NotificationRoute(userInfo: post.userInfo) == .mailboxItem(id: "dr-1"))
    }

    @Test("A data request rings even with her check-ins switch off: it starts a legal deadline (D71)")
    func dataRequestRingsWithTheSwitchOff() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        var prefs = NotificationPrefs.standard
        prefs.clientCheckIns = false
        try DefaultsNotificationPrefsStore(defaults: rig.inbox.defaults).save(prefs)
        let payload: [String: Any] = ["request": "copy", "name": "Ana", "phone": "+5511981234410"]
        await rig.repository.setMailbox([MailboxRig.item(
            try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1"), kind: .datarequest, id: "dr-1"
        )])

        await rig.start()

        #expect(rig.mailbox.messages.map(\.id) == ["dr-1"])
        #expect(rig.notifier.posts.map(\.title) == ["Data request received"])
    }

    // MARK: - Helpers

    private func sealedCheckin(_ rig: MailboxRig) throws -> SealedEnvelope {
        let payload: [String: Any] = [
            "schema": 1, "bookingId": MailboxRig.bookingID, "feeling": "good",
            "submittedAt": "2026-10-01T13:00:00.000Z"
        ]
        return try rig.keys.seal(payload, kind: .checkin, itemId: "ck-1")
    }
}
