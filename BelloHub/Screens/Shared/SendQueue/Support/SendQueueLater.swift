//
//  SendQueueLater.swift
//  BelloHub
//

import Foundation

/// "Later" in the one-by-one sheet (D176): in an hour, tonight or tomorrow. Each lands outside the night and the queue
/// puts a day off right on its own. Pure.
enum SendQueueLater: String, CaseIterable, Identifiable, Sendable {
    case inAnHour
    case tonight
    case tomorrow

    var id: String { rawValue }

    /// "Tonight" is 19:00, offered only before it; "tomorrow" is 10:00 the next day.
    static let tonightMinutes = 19 * 60
    static let tomorrowMinutes = 10 * 60

    /// The choices that make sense at `now`.
    static func options(now: Date, calendar: Calendar) -> [SendQueueLater] {
        allCases.filter { $0.until(now: now, calendar: calendar) != nil }
    }

    /// When the message comes back; nil when the choice has passed (tonight after 19:00).
    func until(now: Date, calendar: Calendar) -> Date? {
        switch self {
        case .inAnHour:
            return SendQueuePlanner.outOfNight(now.addingTimeInterval(3600), calendar: calendar)
        case .tonight:
            let tonight = SendQueuePlanner.at(Self.tonightMinutes, on: now, calendar: calendar)
            return tonight > now ? tonight : nil
        case .tomorrow:
            return SendQueuePlanner.at(
                Self.tomorrowMinutes, on: SendQueuePlanner.day(1, from: now, calendar: calendar), calendar: calendar
            )
        }
    }

    var label: LocalizedStringResource {
        switch self {
        case .inAnHour: LocalizedStringResource("sendQueue.later.inAnHour", defaultValue: "In 1 hour")
        case .tonight: LocalizedStringResource("sendQueue.later.tonight", defaultValue: "Tonight")
        case .tomorrow: LocalizedStringResource("sendQueue.later.tomorrow", defaultValue: "Tomorrow")
        }
    }
}
