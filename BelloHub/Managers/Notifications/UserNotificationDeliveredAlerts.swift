//
//  UserNotificationDeliveredAlerts.swift
//  BelloHub
//

import UserNotifications

/// Reads the delivered notifications of the app and keeps the server mailbox alerts (`kind: "mailbox"`,
/// `alerted: "1"`, D67): their ids only, nothing else of the payload is read.
struct UserNotificationDeliveredAlerts: DeliveredAlertsReading {
    func alertedMailboxItemIDs() async -> Set<String> {
        let delivered = await UNUserNotificationCenter.current().deliveredNotifications()
        return Set(delivered.compactMap { MailboxLocalAlert.alertedItemID(in: $0.request.content.userInfo) })
    }
}
