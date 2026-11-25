//
//  MailboxLocalAlertTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D67 (HOME-02): the server rings for a new sealed item; the app's own alert is only the fallback, and never a second
/// ring for an item whose server alert is shown.
@Suite("MailboxLocalAlert")
struct MailboxLocalAlertTests {
    @Test("A server mailbox push that showed an alert names its item; any other payload names none")
    func alertedItem() {
        #expect(MailboxLocalAlert.alertedItemID(in: ["kind": "mailbox", "id": "ck-1", "alerted": "1"]) == "ck-1")
        #expect(MailboxLocalAlert.alertedItemID(in: ["kind": "mailbox", "id": "ck-1"]) == nil, "a wake-up only")
        #expect(MailboxLocalAlert.alertedItemID(in: ["kind": "booking", "id": "bk-1", "alerted": "1"]) == nil)
        #expect(MailboxLocalAlert.alertedItemID(in: ["kind": "mailbox", "id": "", "alerted": "1"]) == nil)
        #expect(MailboxLocalAlert.alertedItemID(in: ["local": "checkIn", "id": "ck-1"]) == nil, "the app's own")
    }

    @Test("The app rings only while the server is not known to ring and its alert for the item is not shown")
    func rings() {
        #expect(MailboxLocalAlert.rings(itemID: "ck-1", serverAlerts: false, delivered: []))
        #expect(!MailboxLocalAlert.rings(itemID: "ck-1", serverAlerts: true, delivered: []))
        #expect(!MailboxLocalAlert.rings(itemID: "ck-1", serverAlerts: false, delivered: ["ck-1"]))
        #expect(MailboxLocalAlert.rings(itemID: "ck-2", serverAlerts: false, delivered: ["ck-1"]))
    }
}
