//
//  MailboxLocalAlert.swift
//  BelloHub
//

import Foundation

/// Whether the iPhone posts its own alert for a sealed mailbox item (D67, HOME-02). The server's push for a new item
/// is a visible generic alert ("Something new from a client") that carries `alerted: "1"` next to its kind and id;
/// once the app has seen one, the server is known to ring for every item and the app's own alert ("Check-in
/// received", "Health form received") stays only as the fallback of a server that does not (one deployed before D67).
/// An item whose server alert is still in Notification Center never rings a second time either: that covers the first
/// item after the server changed, when the app was closed and never saw the push. Pure.
enum MailboxLocalAlert {
    /// The payload key the server sets on a mailbox push that showed an alert.
    static let alertedKey = "alerted"

    /// The item id of a server mailbox alert (`kind: "mailbox"`, `alerted: "1"`); nil for any other payload.
    static func alertedItemID(in userInfo: [AnyHashable: Any]) -> String? {
        guard userInfo[NotificationRoute.serverKindKey] as? String == "mailbox",
              isAlerted(userInfo),
              let id = userInfo[NotificationRoute.idKey] as? String, !id.isEmpty else { return nil }
        return id
    }

    /// The server rang for this push.
    static func isAlerted(_ userInfo: [AnyHashable: Any]) -> Bool {
        userInfo[alertedKey] as? String == "1"
    }

    /// The app rings for `itemID` only while the server is not known to ring and no server alert for it is shown.
    static func rings(itemID: String, serverAlerts: Bool, delivered: Set<String>) -> Bool {
        !serverAlerts && !delivered.contains(itemID)
    }
}
