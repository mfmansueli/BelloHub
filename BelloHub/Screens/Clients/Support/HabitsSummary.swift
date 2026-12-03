//
//  HabitsSummary.swift
//  BelloHub
//

import Foundation

/// The habits in one line, for their folded row ("Usually books: Afternoons · Visits: 5"). Pure.
enum HabitsSummary {
    static func text(_ habits: ClientHabits, locale: Locale) -> String {
        let visits = LocalizedStringResource(
            "clientProfile.habits.foldVisits", defaultValue: "Visits: \(habits.visits)"
        ).resolved(in: locale)
        guard let period = habits.usualPeriod else { return visits }
        let label = LocalizedStringResource("clientProfile.habits.usuallyBooks").resolved(in: locale)
        return "\(label): \(period.titleResource.resolved(in: locale)) · \(visits)"
    }
}
