//
//  Formatters+TimeParts.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// "6:30" and "PM" apart, for a narrow column; `period` is nil on a 24-hour clock.
    func timeParts(_ date: Date) -> (clock: String, period: String?) {
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: timeZone).hour().minute()
        var clock = ""
        var period = ""
        let formatted = date.formatted(style.attributedStyle)
        for run in formatted.runs {
            let text = String(formatted.characters[run.range])
            if run.dateField == .amPM { period += text } else { clock += text }
        }
        clock = clock.trimmingCharacters(in: .whitespacesAndNewlines)
        return (clock, period.isEmpty ? nil : period)
    }
}
