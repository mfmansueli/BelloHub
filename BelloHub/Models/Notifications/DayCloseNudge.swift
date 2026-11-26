//
//  DayCloseNudge.swift
//  BelloHub
//

import Foundation

/// JOURNEY-04: the one evening nudge that closes a working day. It counts the day's visits still open (nobody marked
/// them completed, a no-show or cancelled) and the records still owed, so a visit she never marked rings too, once, on
/// its own day; after that it waits in Visits to close and in the Alerts badge. It comes after her last visit of the
/// day and never before `earliestMinutes`. Pure: `now`, the calendar and the visits are parameters.
enum DayCloseNudge {
    struct Plan: Equatable, Sendable {
        let fireAt: Date
        /// The day's visits still open, still to close.
        let visitsToClose: Int
        let recordsOwed: Int

        var total: Int { visitsToClose + recordsOwed }
    }

    /// The end of a working day, when nothing is booked late (minutes from midnight).
    static let earliestMinutes = 19 * 60
    /// How long after the day's last visit ends the nudge comes, so it does not ring while she finishes up.
    static let afterLastVisitMinutes = 30

    /// The nudge for today, or for tomorrow once today's has passed. `visits` are hers around these two days (any
    /// status); `recordsOwed` is `RecordPending`'s count. Nil when nothing is open or owed.
    static func plan(visits: [Appointment], recordsOwed: Int, now: Date, calendar: Calendar) -> Plan? {
        let today = calendar.startOfDay(for: now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        for day in [today, tomorrow] {
            let open = visits.filter { $0.status.holdsTime && calendar.isDate($0.startsAt, inSameDayAs: day) }
            guard let evening = calendar.date(
                bySettingHour: earliestMinutes / 60, minute: earliestMinutes % 60, second: 0, of: day,
                matchingPolicy: .nextTime
            ) else { continue }
            let afterLast = open.map(\.endsAt).max()?.addingTimeInterval(TimeInterval(afterLastVisitMinutes * 60))
            let fireAt = max(evening, afterLast ?? evening)
            guard fireAt > now else { continue }
            let plan = Plan(fireAt: fireAt, visitsToClose: open.count, recordsOwed: recordsOwed)
            return plan.total > 0 ? plan : nil
        }
        return nil
    }
}
