//
//  RememberedLine+Text.swift
//  BelloHub
//

import Foundation

extension RememberedLine {
    /// "Since 2 Dec, from the visit": since when, and where it came from.
    func since(formatters: Formatters) -> LocalizedStringResource {
        let day = formatters.shortDate(since)
        return if recordID != nil {
            LocalizedStringResource("clientRecord.line.since.visit", defaultValue: "Since \(day), from the visit")
        } else if responseID != nil {
            LocalizedStringResource("clientRecord.line.since.response", defaultValue: "Since \(day), from an answer")
        } else {
            LocalizedStringResource("clientRecord.line.since", defaultValue: "Since \(day)")
        }
    }

    func sinceText(formatters: Formatters, locale: Locale) -> String {
        since(formatters: formatters).resolved(in: locale)
    }
}
