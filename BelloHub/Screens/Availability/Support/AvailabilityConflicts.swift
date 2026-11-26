//
//  AvailabilityConflicts.swift
//  BelloHub
//

import Foundation

/// The booked visits a change to her hours leaves outside them (SET-06): closing a weekday, shortening a day or adding
/// days off. Only visits still to come that hold time, and only those that fitted her hours before the change, so a
/// visit she booked outside her hours on purpose is not brought up again every time she edits. Pure.
enum AvailabilityConflicts {
    static func leftOut(
        _ appointments: [Appointment], old: AvailabilitySettings, new: AvailabilitySettings, now: Date
    ) -> [Appointment] {
        appointments
            .filter { $0.status.holdsTime && $0.startsAt >= now && fits($0, in: old) && !fits($0, in: new) }
            .sorted { $0.startsAt < $1.startsAt }
    }

    /// Whether the whole visit sits inside one of her working stretches of its day.
    static func fits(_ visit: Appointment, in settings: AvailabilitySettings) -> Bool {
        FreeSlotsCalculator.workingWindows(on: visit.startsAt, settings: settings)
            .contains { $0.start <= visit.startsAt && visit.endsAt <= $0.end }
    }
}
