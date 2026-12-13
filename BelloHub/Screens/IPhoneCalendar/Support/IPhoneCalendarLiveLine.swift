//
//  IPhoneCalendarLiveLine.swift
//  BelloHub
//

import Foundation

/// The live line under "Hide names" (MR-F2): how an event of hers reads in the iPhone's calendar, with the title the
/// calendar writer uses (`integrations.apple.eventTitle`, quoted in the string) and a sample hour, 10:00 to 11:00,
/// in her clock format.
enum IPhoneCalendarLiveLine {
    static func text(locale: Locale) -> String {
        let formatter = DateIntervalFormatter()
        formatter.locale = locale
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        let start = Date(timeIntervalSince1970: 10 * 3600)
        let range = formatter.string(from: start, to: start.addingTimeInterval(3600))
        return LocalizedStringResource(
            "iPhoneCalendar.live", defaultValue: "In your calendar: “Bello Hub appointment · \(range)”"
        ).resolved(in: locale)
    }
}
