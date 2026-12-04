//
//  HomeVisitChipsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// Home's rows carry a chip only for what is not the normal course of a day (canvas inicio-2026-12).
@Suite("HomeVisitChips")
struct HomeVisitChipsTests {
    @Test("Not confirmed, cancelled and no-show say so; confirmed and completed say nothing")
    func whichStatusesShow() {
        let shown = AppointmentStatus.allCases.filter(HomeVisitChips.showsStatus)

        #expect(Set(shown) == [.booked, .cancelled, .noShow])
    }
}
