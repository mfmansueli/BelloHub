//
//  UserNotificationPoster.swift
//  BelloHub
//

import Foundation
import UserNotifications

/// The real one: `UNUserNotificationCenter` with a nil trigger (delivered at once), or a time trigger when quiet hours
/// hold the alert. Silently does nothing when she has not allowed notifications.
struct UserNotificationPoster: ImmediateNotifying {
    func post(id: String, threadID: String, title: String, body: String) async {
        await post(LocalAlert(id: id, threadID: threadID, title: title, body: body))
    }

    func post(id: String, threadID: String, title: String, body: String, userInfo: [String: String]) async {
        await post(LocalAlert(id: id, threadID: threadID, title: title, body: body, userInfo: userInfo))
    }

    func post(_ alert: LocalAlert) async {
        let content = UNMutableNotificationContent()
        content.title = alert.title
        content.body = alert.body
        content.sound = .default
        content.threadIdentifier = alert.threadID
        content.userInfo = alert.userInfo
        let delay = alert.deliverAt.map { $0.timeIntervalSinceNow } ?? 0
        let trigger = delay > 1 ? UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false) : nil
        let request = UNNotificationRequest(identifier: alert.id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
