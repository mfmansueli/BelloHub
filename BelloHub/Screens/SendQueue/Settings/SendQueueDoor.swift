//
//  SendQueueDoor.swift
//  BelloHub
//

import SwiftUI

/// "When to suggest": the one door to the queue's settings (the kinds, their times and the notice, D176), with what is
/// on now as its value. It closes the full queue and, since MR-G3 (FD-56), the "To send" part of Alerts, where she
/// wonders "why did this show up now?". Nothing shows while the notification settings are not in the environment.
struct SendQueueDoor: View {
    let formatters: Formatters
    var identifier = "sendQueue.whenToSuggest"

    @Environment(NotificationSettingsService.self) private var notifications: NotificationSettingsService?
    @Environment(\.locale) private var locale

    var body: some View {
        if let notifications {
            let prefs = notifications.prefs
            let time = formatters.time(minutes: prefs.reminderTimeMinutes)
            ListCard(dividerInset: 72) {
                NavigationLink { SendQueueSettingsView() } label: {
                    LinkedSettingRow(
                        icon: .send, area: .messages, title: Text("sendQueue.door.whenToSuggest"),
                        value: Text(verbatim: SendQueueDoorText.value(prefs, reminderTime: time, locale: locale))
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier(identifier)
            }
            .environment(\.isOnMist, false)
        }
    }
}
