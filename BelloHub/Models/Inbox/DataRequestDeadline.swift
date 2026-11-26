//
//  DataRequestDeadline.swift
//  BelloHub
//

import Foundation

/// The legal time to answer a client's copy or deletion request (D71, JOURNEY-01): 15 days in Brazil (LGPD art. 19),
/// one month elsewhere (GDPR art. 12(3), and the app's default for other markets). Counted from when the client sent
/// it, in her business's region. A reminder for her, not legal advice. Pure.
enum DataRequestDeadline {
    static func due(receivedAt: Date, regionCode: String?, calendar: Calendar) -> Date {
        if regionCode?.uppercased() == "BR" {
            return calendar.date(byAdding: .day, value: 15, to: receivedAt) ?? receivedAt
        }
        return calendar.date(byAdding: .month, value: 1, to: receivedAt) ?? receivedAt
    }
}
