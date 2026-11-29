//
//  DayBrief.swift
//  BelloHub
//

import Foundation

/// What the line under the week strip says about a day (D118): how many clients it has, then what is free:
/// "4 clients today · free 16:00–18:00". The count is This week's (`WeekSummary.isCounted`: visits that hold their
/// time and the finished ones, never a cancelled visit or a no-show); what is free comes from `FreeWindows`, the
/// booking page's rule. Pure; `now` comes in.
struct DayBrief: Equatable, Sendable {
    enum Free: Equatable, Sendable {
        /// Nothing to add after the count: the day is over (a day before today, or today after her last hour).
        case over
        /// A day she does not work (a weekday off or a day she closed).
        case dayOff
        /// Working time is left, but no stretch of the day holds her shortest service.
        case full
        /// Nothing booked or blocked, and the whole working day still ahead.
        case allDay
        /// One or two free stretches, said one by one.
        case stretches([DateInterval])
        /// Three or more: how many, and when the first one starts.
        case many(count: Int, firstStart: Date)
    }

    /// The most free stretches the line lists; more are summarized.
    static let listedStretches = 2

    /// The visits that count (This week's rule), named for what the line says: her clients.
    let clients: Int
    let isToday: Bool
    let free: Free

    /// `windows` are the day's `FreeWindows` for the same `input`.
    static func make(day: Date, windows: [FreeWindow], _ input: FreeWindows.Input, days: CalendarDays) -> DayBrief {
        let now = input.now
        let interval = days.interval(of: day)
        let onDay = input.appointments.filter { $0.interval.intersection(with: interval) != nil }
        let clients = onDay.filter(WeekSummary.isCounted).count
        let isToday = days.isSameDay(day, now)
        let working = FreeSlotsCalculator.workingWindows(
            on: day, settings: input.settings.inTimeZone(days.calendar.timeZone)
        )
        let free: Free
        if working.isEmpty {
            free = .dayOff
        } else if let last = working.last, last.end <= now {
            free = .over
        } else if windows.isEmpty {
            // Late today, what is left of her hours may be too short for a visit while the day had room earlier: it is
            // over for booking, not "fully booked".
            var fromStart = input
            fromStart.now = interval.start
            let hadRoom = isToday && !FreeWindows.windows(on: day, fromStart, days: days).isEmpty
            free = hadRoom ? .over : .full
        } else if clients == 0, !onDay.contains(where: { $0.status.holdsTime }),
                  !input.blocks.contains(where: { $0.interval.intersection(with: interval) != nil }),
                  let first = working.first, first.start >= now {
            free = .allDay
        } else if windows.count <= listedStretches {
            free = .stretches(windows.map(\.interval))
        } else {
            free = .many(count: windows.count, firstStart: windows[0].interval.start)
        }
        return DayBrief(clients: clients, isToday: isToday, free: free)
    }
}
