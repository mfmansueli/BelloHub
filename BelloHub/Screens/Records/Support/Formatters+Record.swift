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
