//
//  SendQueueTimingText.swift
//  BelloHub
//

import Foundation

/// When a kind of message is suggested, in words under its switch on Messages to send (MR-G2, D327): "The day before,
/// at 18:00", "2 h after the visit", "The next day, at 10:00", "On the day, at 09:00". Pure: the kind's timing and her
/// values come in, the words go out.
enum SendQueueTimingText {
    /// `time` is the kind's clock time in her format; `hours` the hours after the visit.
    static func text(for kind: SendQueueKind, time: String, hours: Int, locale: Locale) -> String {
        switch kind.timing {
        case .reminderHour:
            LocalizedStringResource("sendQueue.timing.dayBefore", defaultValue: "The day before, at \(time)")
                .resolved(in: locale)
        case .afterEnd:
            LocalizedStringResource("sendQueue.timing.hoursAfter", defaultValue: "\(hours)\u{00A0}h after the visit")
                .resolved(in: locale)
        case .afterStart:
            LocalizedStringResource(
                "sendQueue.settings.hoursAfterStart", defaultValue: "\(hours) hours after it starts"
            ).resolved(in: locale)
        case .clock:
            clockText(for: kind, time: time, locale: locale)
        }
    }

    private static func clockText(for kind: SendQueueKind, time: String, locale: Locale) -> String {
        switch kind {
        case .howDidItGo:
            LocalizedStringResource("sendQueue.timing.nextDay", defaultValue: "The next day, at \(time)")
                .resolved(in: locale)
        case .birthday:
            LocalizedStringResource("sendQueue.timing.onTheDay", defaultValue: "On the day, at \(time)")
                .resolved(in: locale)
        default:
            LocalizedStringResource("notificationSettings.dailySummary.at", defaultValue: "At \(time)")
                .resolved(in: locale)
        }
    }

    /// "Example: today at 18:00, Ana's reminder (tomorrow, 10:00, Facial) is ready in To send.": the reminder with a
    /// sample client, read as she would meet it.
    static func example(reminderTime time: String, when: String, service: String, locale: Locale) -> String {
        let name = "Ana"
        return LocalizedStringResource(
            "sendQueue.settings.example",
            defaultValue: "Example: today at \(time), \(name)'s reminder (\(when), \(service)) is ready in To send."
        ).resolved(in: locale)
    }
}
