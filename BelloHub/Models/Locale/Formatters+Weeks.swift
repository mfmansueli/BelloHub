//
//  Formatters+Weeks.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// "4 weeks", spelled out: a chip has the room, and "4 wk" reads as a code in several languages ("Come back in",
    /// the visit form). The record keeps the short form (`weeks(_:)`), which the return reminders read.
    func weeksSpelled(_ value: Int) -> String {
        Duration.seconds(value * 7 * 86_400).formatted(
            Duration.UnitsFormatStyle(allowedUnits: [.weeks], width: .wide).locale(locale)
        )
    }
}
