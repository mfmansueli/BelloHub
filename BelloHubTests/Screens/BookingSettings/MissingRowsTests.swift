//
//  MissingRowsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// Go online lights the missing rows in the order she sees them (D261), not the rule's order.
@Suite("MissingRows")
struct MissingRowsTests {
    private func readiness(hasName: Bool = true) -> BookingReadiness {
        var setup = BookingSetup.starter(now: TestClock.now)
        setup.workplaceMode = .studio
        return BookingReadiness.evaluate(
            slug: nil, setup: setup, services: ServicesReadiness(active: 1, waiting: 1, gap: .noValue),
            hoursAreStarter: false, hasBookableDay: false, hasName: hasName
        )
    }

    @Test("Rows in the list's order: link, place, services, hours")
    func listOrder() {
        let rows = MissingRows.rows(for: [.link, .services, .hours, .place], in: readiness())
        #expect(rows == [.link, .place, .services, .hours])
    }

    @Test("Her name comes first when it has a row")
    func nameFirst() {
        #expect(MissingRows.rows(for: [.hours, .name], in: readiness(hasName: false)) == [.name, .hours])
    }

    @Test("Nothing missing lights nothing")
    func none() {
        #expect(MissingRows.rows(for: [], in: readiness()).isEmpty)
    }
}
