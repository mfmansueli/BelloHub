//
//  BookingSetupSummary.swift
//  BelloHub
//

import Foundation

/// The one-line summaries under the rows of the booking screens ("Free up to 24 h before · limit of 2 no-shows",
/// "Paused until Oct 20"). One owner, so the booking page and More say the same thing.
enum BookingSetupSummary {
    /// "Free up to 24 h before · limit of 2 no-shows": the value of the Cancellations and no-shows row (MR-BB5); the
    /// limit only while Protect my calendar is on.
    static func policy(_ cancellation: CancellationPolicy, noShow: NoShowPolicy, locale: Locale) -> String {
        let hours = cancellation.freeWindowHours
        let free = LocalizedStringResource(
            "bookingSettings.policy.value.free", defaultValue: "Free up to \(hours)\u{00A0}h before"
        ).resolved(in: locale)
        guard noShow.isOn else { return free }
        let limit = LocalizedStringResource(
            "bookingSettings.policy.value.limit", defaultValue: "limit of \(noShow.limit) no-shows"
        ).resolved(in: locale)
        return "\(free) · \(limit)"
    }

    /// "Paused until Jan 5": the day a paused page opens again, said the same way on the More row, the Accepting
    /// bookings row and the link card's status (MR-BB5, MR-BB14).
    static func pausedUntil(_ day: Date, formatters: Formatters) -> LocalizedStringResource {
        let date = formatters.dayMonth(day)
        return LocalizedStringResource("more.row.bookingPage.pausedUntil", defaultValue: "Paused until \(date)")
    }

    /// The More row of the booking page: whether it takes bookings, and until when it is paused.
    static func page(_ settings: BookingPageSettings, now: Date, timeZone: TimeZone, formatters: Formatters)
        -> LocalizedStringResource {
        switch BookingPause.state(of: settings, now: now, timeZone: timeZone) {
        case .accepting:
            return LocalizedStringResource("more.row.bookingPage.taking", defaultValue: "Taking bookings")
        case .paused(let until?):
            return pausedUntil(until, formatters: formatters)
        case .paused(nil):
            return LocalizedStringResource("more.row.bookingPage.paused", defaultValue: "Paused")
        }
    }
}
