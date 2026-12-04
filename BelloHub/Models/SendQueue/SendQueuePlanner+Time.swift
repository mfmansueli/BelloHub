//
//  SendQueuePlanner+Time.swift
//  BelloHub
//

import Foundation

/// Where a message's time lands: out of the night (21:00 to 8:00) and onto a day she works.
extension SendQueuePlanner {
    /// `minutes` after midnight on `day`'s date, in her calendar (a time a clock change skips moves on).
    static func at(_ minutes: Int, on day: Date, calendar: Calendar) -> Date {
        calendar.date(
            bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: calendar.startOfDay(for: day),
            matchingPolicy: .nextTime
        ) ?? day
    }

    static func minutesOfDay(_ date: Date, calendar: Calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Before 8:00 waits for 8:00; from 21:00 on waits for 8:00 the next morning.
    static func outOfNight(_ date: Date, calendar: Calendar) -> Date {
        let minutes = minutesOfDay(date, calendar: calendar)
        if minutes < morningMinutes { return at(morningMinutes, on: date, calendar: calendar) }
        guard minutes >= nightStartMinutes,
              let next = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date))
        else { return date }
        return at(morningMinutes, on: next, calendar: calendar)
    }

    /// Out of the night, then onto the first day she works from then on, at the same time of day ("it waits for her
    /// to be back").
    static func placed(_ date: Date, input: Input) -> Date {
        let calendar = input.calendar
        let day = outOfNight(date, calendar: calendar)
        guard !input.workdays.isWorking(day), let back = input.workdays.firstWorking(onOrAfter: day) else { return day }
        return at(minutesOfDay(day, calendar: calendar), on: back, calendar: calendar)
    }

    /// The kind's clock time on `day`, placed.
    static func placed(_ kind: SendQueueKind, on day: Date, input: Input) -> Date {
        placed(at(input.prefs.sendQueue.minutes(for: kind), on: day, calendar: input.calendar), input: input)
    }

    /// When a message due at `due` stops being sendable, by its kind's window.
    static func expiry(of kind: SendQueueKind, due: Date, about date: Date, calendar: Calendar) -> Date? {
        switch kind.window {
        case .beforeVisit(let minutes)?: date.addingTimeInterval(-TimeInterval(minutes * 60))
        case .days(let days)?: calendar.date(byAdding: .day, value: days, to: due)
        case .daysAfterDate(let days)?:
            calendar.date(byAdding: .day, value: days + 1, to: calendar.startOfDay(for: date))
        case nil: nil
        }
    }

    static func day(_ offset: Int, from date: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: date)) ?? date
    }
}
