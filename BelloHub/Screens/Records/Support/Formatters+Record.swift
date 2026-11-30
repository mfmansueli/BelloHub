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

    /// "3 hr, 20 min" for the time left before a record locks.
    func remaining(_ interval: TimeInterval) -> String {
        let minutes = max(1, Int((interval / 60).rounded(.up)))
        let duration = Duration.seconds(minutes * 60)
        return duration.formatted(
            .units(allowed: [.hours, .minutes], width: .abbreviated).locale(locale)
        )
    }
}
