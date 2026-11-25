//
//  UserNotificationPoster.swift
//  BelloHub
//

import Foundation
import UserNotifications

/// The real one: `UNUserNotificationCenter` with a nil trigger (delivered at once). Silently does nothing when she
/// has not allowed notifications.
struct UserNotificationPoster: ImmediateNotifying {
    func post(id: String, threadID: String, title: String, body: String) async {
        await post(id: id, threadID: threadID, title: title, body: body, userInfo: [:])
    }

    func post(id: String, threadID: String, title: String, body: String, userInfo: [String: String]) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.threadIdentifier = threadID
        content.userInfo = userInfo
        let request = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
