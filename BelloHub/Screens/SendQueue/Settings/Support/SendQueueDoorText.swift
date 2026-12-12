//
//  SendQueueDoorText.swift
//  BelloHub
//

import Foundation

/// The value of "When to suggest" at the end of Alerts › To send (MR-G3, D327): "Reminder the day before at 18:00 · 4
/// kinds on". The door she needed where she wonders "why did this come up now?". Pure.
enum SendQueueDoorText {
    /// The kinds Messages to send lists that are on.
    static func kindsOn(_ prefs: NotificationPrefs) -> Int {
        SendQueueSettingsViewModel.order.filter { kind in
            kind == .reminder ? prefs.clientRemindersEnabled : prefs.sendQueue.isOn(kind)
        }.count
    }

    static func value(_ prefs: NotificationPrefs, reminderTime: String, locale: Locale) -> String {
        var parts: [String] = []
        if prefs.clientRemindersEnabled {
            parts.append(LocalizedStringResource(
                "sendQueue.door.reminder", defaultValue: "Reminder the day before at \(reminderTime)"
            ).resolved(in: locale))
        }
        let count = kindsOn(prefs)
        parts.append(LocalizedStringResource("sendQueue.door.kindsOn", defaultValue: "\(count) kinds on")
            .resolved(in: locale))
        return parts.joined(separator: SettingsStatusText.separator)
    }
}
