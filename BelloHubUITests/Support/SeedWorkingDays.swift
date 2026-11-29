//
//  SeedWorkingDays.swift
//  BelloHubUITests
//

import Foundation

/// The working days of the seeded workspace (`-uiSeed onboarded`, `-uiSeed clients` without `-uiCalendar`): Monday to
/// Friday in São Paulo (`AvailabilitySettings.starter`). Calendar tests swipe to the next working day or day off with
/// it, whatever day they run.
enum SeedWorkingDays {
    static var saoPaulo: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        return calendar
    }

    static func isWorkingDay(_ date: Date) -> Bool {
        (2...6).contains(saoPaulo.component(.weekday, from: date))
    }

    /// The first day after today (and after `after` days) that is, or is not, a working day, and how many days away.
    static func next(working: Bool, after: Int = 0, now: Date = Date()) -> (date: Date, offset: Int) {
        let today = saoPaulo.startOfDay(for: now)
        for offset in (after + 1)...(after + 8) {
            guard let day = saoPaulo.date(byAdding: .day, value: offset, to: today) else { continue }
            if isWorkingDay(day) == working { return (day, offset) }
        }
        return (today, 0)
    }
}
