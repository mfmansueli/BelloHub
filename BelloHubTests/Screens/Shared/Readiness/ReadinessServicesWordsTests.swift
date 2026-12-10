//
//  ReadinessServicesWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the services row shows on Booking page (B2, B4) and on the setup's Ready step (O4).
@MainActor
@Suite("ReadinessServicesWords")
struct ReadinessServicesWordsTests {
    private func words(_ active: Int, waiting: Int, gap: GoOnlineMinimums.ServicesGap?, state: BookingReadiness.State)
        -> ReadinessServicesWords {
        ReadinessServicesWords(services: ServicesReadiness(active: active, waiting: waiting, gap: gap), state: state)
    }

    @Test("No values on Booking page: the amber 'No price' chip and 'Set your services' prices', not 'Required'")
    func setPricesOnBookingPage() {
        let row = words(4, waiting: 4, gap: .noValue, state: .missing)
        #expect(row.status == .missingValue)
        #expect(row.count == 4)
        #expect(row.note?.key == "readiness.services.setPrices")
        #expect(!row.noteIsWarning)
    }

    @Test("No values on Ready: a neutral next step, no chip and no check (O4)")
    func nextStepOnReady() {
        let row = words(4, waiting: 4, gap: .noValue, state: .nextStep)
        #expect(row.status == .nextStep)
        #expect(ChecklistRow.chip(for: row.status) == nil)
        #expect(row.note?.key == "readiness.services.pricesNext")
    }

    @Test("Done with others waiting: the count and a calm review line")
    func review() {
        let row = words(5, waiting: 4, gap: nil, state: .done)
        #expect(row.status == .done && row.count == 5)
        #expect(row.note?.key == "readiness.services.review")
        #expect(!row.noteIsWarning)
    }

    @Test("Nothing to book for another reason: Required with the reason")
    func otherReasons() {
        let none = words(0, waiting: 0, gap: .noServices, state: .missing)
        #expect(none.status == .missing && none.count == nil && none.noteIsWarning)
        #expect(none.note?.key == "readiness.services.none")
        let off = words(0, waiting: 0, gap: .allOff, state: .missing)
        #expect(off.note?.key == "readiness.services.allOff")
    }

    @Test("All set: only the count")
    func allSet() {
        let row = words(3, waiting: 0, gap: nil, state: .done)
        #expect(row.status == .done && row.count == 3 && row.note == nil)
    }
}
