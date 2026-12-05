//
//  HabitsSummaryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HabitsSummary")
struct HabitsSummaryTests {
    private let locale = Locale(identifier: "en_US")

    private func habits(visits: Int, period: DayPeriod?) -> ClientHabits {
        ClientHabits(
            visits: visits, cancelled: 0, noShows: 0, lateCancellations: 0, cancellationRate: nil, cancelsOften: false,
            returnsEveryWeeks: nil, usualPeriod: period, mostBookedService: nil, lastVisit: nil,
            reminderResponseDays: nil
        )
    }

    @Test("The folded row says when she usually books and how many visits; with no habit yet, only the visits")
    func line() {
        #expect(HabitsSummary.text(habits(visits: 0, period: nil), locale: locale) == "Visits: 0")
        #expect(HabitsSummary.text(habits(visits: 5, period: .afternoon), locale: locale)
            == "Usually books: Afternoons · Visits: 5")
    }
}
