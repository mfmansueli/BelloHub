//
//  CheckInReminder.swift
//  BelloHub
//

import Foundation

/// "Remind me tomorrow" after a visit with a reaction (RECORDS-TREATMENT-14): a nudge to her to ask the client how she
/// is. Only the client's id is kept, never a name, and the notification's text is generic like every other.
struct CheckInReminder: Codable, Hashable, Sendable {
    /// Tomorrow morning at this time (minutes from midnight, business time zone).
    static let morningMinutes = 10 * 60

    let clientID: UUID
    let fireAt: Date
    /// The reaction note it was set for, so a tap opens that note (JOURNEY-14); nil for one set after a visit, or one
    /// stored before this existed, which opens the client's record.
    var incidentID: UUID?

    /// Tomorrow at 10:00 in `calendar`'s zone.
    static func tomorrowMorning(after now: Date, calendar: Calendar) -> Date {
        let today = calendar.startOfDay(for: now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? now.addingTimeInterval(86_400)
        return calendar.date(
            bySettingHour: morningMinutes / 60, minute: morningMinutes % 60, second: 0, of: tomorrow,
            matchingPolicy: .nextTime
        ) ?? tomorrow
    }

    /// One reminder per client (the newest wins); the ones already past are gone.
    static func adding(_ reminder: CheckInReminder, to list: [CheckInReminder], now: Date) -> [CheckInReminder] {
        (list.filter { $0.clientID != reminder.clientID } + [reminder]).filter { $0.fireAt > now }
    }
}
