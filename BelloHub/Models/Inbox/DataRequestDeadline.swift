//
//  DataRequestDeadline.swift
//  BelloHub
//

import Foundation

/// The legal time to answer a client's copy or deletion request (D71, D73, JOURNEY-01), only where it is verified:
/// 15 days for a business in Brazil (LGPD art. 19), one month in the EU/EEA and the UK (GDPR art. 12(3)). Anywhere
/// else, or with no business region yet, there is no date (nil): other markets have their own deadlines, some much
/// shorter, and the card would state a wrong one as a fact until the wave-5 legal pass sets each market's. Counted
/// from when the client sent it, in her business's region (`ProfessionalProfile.regionCode`). A reminder for her,
/// not legal advice. Pure.
enum DataRequestDeadline {
    /// The EU's 27 members, the rest of the EEA (Iceland, Liechtenstein, Norway) and the UK (UK GDPR), ISO 3166-1.
    static let oneMonthRegions: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT", "LU",
        "MT", "NL", "PL", "PT", "RO", "SK", "SI", "ES", "SE",
        "IS", "LI", "NO",
        "GB"
    ]

    /// The day the answer is due, or nil where the deadline is not verified (D73: the card then says "answer as soon
    /// as you can").
    static func due(receivedAt: Date, regionCode: String?, calendar: Calendar) -> Date? {
        guard let region = regionCode?.uppercased() else { return nil }
        if region == "BR" {
            return calendar.date(byAdding: .day, value: 15, to: receivedAt) ?? receivedAt
        }
        guard oneMonthRegions.contains(region) else { return nil }
        return calendar.date(byAdding: .month, value: 1, to: receivedAt) ?? receivedAt
    }
}
