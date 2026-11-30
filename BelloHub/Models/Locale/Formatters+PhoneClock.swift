//
//  Formatters+PhoneClock.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// The same formatters on another clock, in the same language. Dates and times of her business (appointments, a
    /// visit's day) read in the business time zone (D25); a moment that just happened on this iPhone ("Draft saved at
    /// 00:07", "editable until tomorrow, 00:07") reads on the iPhone's own clock, the one in the status bar. With the
    /// business in São Paulo and the iPhone in Lisbon the draft line said 20:07 while the status bar said 00:07
    /// (owner, 2026-11-30).
    func onPhoneClock(_ zone: TimeZone) -> Formatters {
        Formatters(locale: locale, timeZone: zone, currencyCode: currencyCode, firstWeekday: calendar.firstWeekday)
    }
}
