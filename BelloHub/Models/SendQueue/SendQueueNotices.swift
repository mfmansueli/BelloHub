//
//  SendQueueNotices.swift
//  BelloHub
//

import Foundation

/// When the iPhone tells her that messages wait (D176): on each working day, when the first message of the day is due
/// and once more when one is due 3 hours or more later, so at most 2 a day. The text only carries a count
/// (`NotificationTexts`), never a name or a service. No notice while she is in the app (`LocalNotificationKind`).
/// Pure.
enum SendQueueNotices {
    struct Notice: Equatable, Sendable {
        let fireAt: Date
        /// The messages due by then that day (with the ones already waiting, today).
        let count: Int
    }

    static let maximumPerDay = 2
    /// The second notice of a day waits at least this long after the first.
    static let gapMinutes = 180

    static func plan(_ queue: SendQueue, now: Date, workdays: SendQueueWorkdays) -> [Notice] {
        let calendar = workdays.calendar
        let today = calendar.startOfDay(for: now)
        let ahead = (queue.laterToday + queue.upcoming).map(\.due).filter { $0 > now }
        let byDay = Dictionary(grouping: ahead) { calendar.startOfDay(for: $0) }
        return byDay.keys.sorted().flatMap { day -> [Notice] in
            guard workdays.isWorking(day), let dues = byDay[day]?.sorted(), let first = dues.first else { return [] }
            let waiting = day == today ? queue.now.count : 0
            var notices = [Notice(fireAt: first, count: dues.filter { $0 <= first }.count + waiting)]
            let later = first.addingTimeInterval(TimeInterval(gapMinutes * 60))
            if let second = dues.first(where: { $0 >= later }) {
                // Only what came due since the first notice: what that one counted, she has already been told.
                notices.append(Notice(fireAt: second, count: dues.filter { $0 > first && $0 <= second }.count))
            }
            return Array(notices.prefix(maximumPerDay))
        }
    }
}
