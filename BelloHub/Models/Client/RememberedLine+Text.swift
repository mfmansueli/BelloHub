//
//  RememberedLine+Text.swift
//  BelloHub
//

import Foundation

extension RememberedLine {
    /// "Since 2 Dec, from the visit": since when, and where it came from. With `now` the year shows only when it is not
    /// this one (a screen); without it, always (a document).
    func since(formatters: Formatters, now: Date? = nil) -> LocalizedStringResource {
        let day = now.map { formatters.recentDate(since, now: $0) } ?? formatters.shortDate(since)
        return if recordID != nil {
            LocalizedStringResource("clientRecord.line.since.visit", defaultValue: "Since \(day), from the visit")
        } else if responseID != nil {
            Self.sinceAnswer(day)
        } else {
            LocalizedStringResource("clientRecord.line.since", defaultValue: "Since \(day)")
        }
    }

    /// "Since 2 Dec, from an answer", also for a field she keeps from an answer.
    static func sinceAnswer(_ day: String) -> LocalizedStringResource {
        LocalizedStringResource("clientRecord.line.since.response", defaultValue: "Since \(day), from an answer")
    }

    func sinceText(formatters: Formatters, locale: Locale) -> String {
        since(formatters: formatters).resolved(in: locale)
    }
}
