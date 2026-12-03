//
//  Formatters+Record.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// "Mar 2025", for "Client since" on the record's hero (D128).
    func monthYear(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone)
            .year().month(.abbreviated))
    }

    /// "3": the day of a timeline row, over its month.
    func dayNumber(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).day())
    }

    /// "Dec": the month under that day.
    func monthShort(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).month(.abbreviated))
    }

    /// "December", "December 2025" when the year is not this one: the header of a month of the timeline.
    func monthHeader(_ date: Date, now: Date) -> String {
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).month(.wide)
        let isThisYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        // Capitalized as a title: Portuguese and Spanish write months in lower case inside a sentence.
        let text = date.formatted(isThisYear ? style : style.year())
        return text.prefix(1).uppercased(with: locale) + text.dropFirst()
    }

    /// "Sep – Nov", "Nov" within one month, with the year when it is not this one: when a treatment's sessions were.
    func monthSpan(from first: Date, to last: Date, now: Date) -> String {
        let start = min(first, last)
        let end = max(first, last)
        func year(_ date: Date) -> Int { calendar.component(.year, from: date) }
        let isThisYear = year(start) == year(now) && year(end) == year(now)
        if calendar.isDate(start, equalTo: end, toGranularity: .month) {
            let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).month(.abbreviated)
            return end.formatted(isThisYear ? style : style.year())
        }
        let style = Date.IntervalFormatStyle(locale: locale, calendar: calendar, timeZone: timeZone)
            .month(.abbreviated)
        return (start..<end).formatted(isThisYear ? style : style.year())
    }

    /// "3 hr, 20 min" for the time left before a record locks.
    func remaining(_ interval: TimeInterval) -> String {
        let minutes = max(1, Int((interval / 60).rounded(.up)))
        let duration = Duration.seconds(minutes * 60)
        return duration.formatted(
            .units(allowed: [.hours, .minutes], width: .abbreviated).locale(locale)
        )
    }
}
