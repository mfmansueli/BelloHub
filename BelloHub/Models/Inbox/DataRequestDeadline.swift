//
//  DataRequestDeadline.swift
//  BelloHub
//

import Foundation

/// The time to answer a client's copy or deletion request (D71, D73, D99, JOURNEY-01), only where the legal pass set
/// it: the law's deadline, or the shorter time that market's legal texts promise the client (`legal/data-requests`),
/// so the card never shows a date later than what the client was told. Anywhere else, or with no business region
/// yet, there is no date (nil) and the card says "answer as soon as you can". Counted from when the client sent it,
/// in her business's region (`ProfessionalProfile.regionCode`). A reminder for her, not legal advice. Pure.
enum DataRequestDeadline {
    /// How long a market gives: calendar days, calendar months or business days (Monday to Friday; public holidays are
    /// not counted out, so the date can only come early, never late).
    enum Period: Equatable, Sendable {
        case days(Int)
        case months(Int)
        case businessDays(Int)
    }

    /// The EU's 27 members, the rest of the EEA (Iceland, Liechtenstein, Norway) and the UK (UK GDPR), ISO 3166-1.
    static let oneMonthRegions: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT", "LU",
        "MT", "NL", "PL", "PT", "RO", "SK", "SI", "ES", "SE",
        "IS", "LI", "NO",
        "GB"
    ]

    /// The markets outside the one-month set, each with its source (D99). The United Arab Emirates, the other Latin
    /// American countries, Australia, New Zealand and South Africa have no entry: their laws set no number we verified.
    static let otherRegions: [String: Period] = [
        "BR": .days(15),            // LGPD art. 19 II: the full access declaration within 15 days
        "TR": .days(30),            // KVKK art. 13: at the latest within thirty days
        "SA": .days(30),            // PDPL Implementing Regulation: within 30 days of the request
        "CH": .days(30),            // revDSG art. 25 with DSV art. 18: within 30 days
        "IN": .days(30),            // the hi texts promise 30 days, inside the DPDP Rules' 90 days for grievances
        "US": .days(30),            // the en texts promise 30 days, inside the 45 days of CCPA and the other state laws
        "MX": .businessDays(20),    // LFPDPPP: an answer within 20 business days
        "ID": .days(3)              // UU PDP arts. 30 and 32: access and correction within 3 x 24 hours
    ]

    /// The period of a business region, or nil where none is set.
    static func period(regionCode: String?) -> Period? {
        guard let region = regionCode?.uppercased(), !region.isEmpty else { return nil }
        if oneMonthRegions.contains(region) { return .months(1) }
        return otherRegions[region]
    }

    /// The day the answer is due, or nil where no deadline is set (D73: the card then says "answer as soon as you
    /// can").
    static func due(receivedAt: Date, regionCode: String?, calendar: Calendar) -> Date? {
        guard let period = period(regionCode: regionCode) else { return nil }
        switch period {
        case .days(let count):
            return calendar.date(byAdding: .day, value: count, to: receivedAt) ?? receivedAt
        case .months(let count):
            return calendar.date(byAdding: .month, value: count, to: receivedAt) ?? receivedAt
        case .businessDays(let count):
            return addingBusinessDays(count, to: receivedAt, calendar: calendar)
        }
    }

    /// `count` weekdays after `date`, the same time of day: a request sent on a Saturday counts from Monday.
    /// Saturday and Sunday by the Gregorian weekday numbers (7 and 1), not `isDateInWeekend`, whose weekend follows
    /// the calendar's locale (Friday and Saturday in some) while the markets with business days here rest on those two.
    private static func addingBusinessDays(_ count: Int, to date: Date, calendar: Calendar) -> Date {
        var day = date
        var left = count
        while left > 0 {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { return day }
            day = next
            let weekday = calendar.component(.weekday, from: day)
            if weekday != 1 && weekday != 7 { left -= 1 }
        }
        return day
    }
}
