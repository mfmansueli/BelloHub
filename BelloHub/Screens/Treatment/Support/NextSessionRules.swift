//
//  NextSessionRules.swift
//  BelloHub
//

import Foundation

/// When to suggest the next visit (5.9): the service's own follow-up interval when she set one, four weeks
/// otherwise, counted from the visit. A date that already passed (she is documenting an old visit) counts from today.
enum NextSessionRules {
    static let fallbackWeeks = 4
    static let weekChoices = [1, 2, 3, 4, 6, 8, 12]

    static func suggestedWeeks(serviceFollowUpWeeks: Int?) -> Int {
        guard let weeks = serviceFollowUpWeeks, weeks > 0 else { return fallbackWeeks }
        return weeks
    }

    /// The choices to show: the usual ones, plus the service's own interval when it is not among them.
    static func choices(including weeks: Int) -> [Int] {
        weekChoices.contains(weeks) ? weekChoices : (weekChoices + [weeks]).sorted()
    }

    /// The minutes a suggested return time is rounded to: a visit that ended at 15:07 suggests 15:00, a time she
    /// would book, not the minute the record was written.
    static let roundingMinutes = 15

    static func date(afterVisit visit: Date, weeks: Int, now: Date, calendar: Calendar) -> Date {
        let counted = calendar.date(byAdding: .weekOfYear, value: weeks, to: visit) ?? visit
        let date = counted >= now ? counted : calendar.date(byAdding: .weekOfYear, value: weeks, to: now) ?? now
        return rounded(date, calendar: calendar)
    }

    /// The nearest quarter hour (`roundingMinutes`) in `calendar`'s zone; a half way time goes forward.
    static func rounded(_ date: Date, calendar: Calendar) -> Date {
        let parts = calendar.dateComponents([.minute, .second], from: date)
        let minutes = (parts.minute ?? 0) * 60 + (parts.second ?? 0)
        let step = roundingMinutes * 60
        let remainder = minutes % step
        let shift = remainder * 2 >= step ? step - remainder : -remainder
        return date.addingTimeInterval(TimeInterval(shift))
    }
}
