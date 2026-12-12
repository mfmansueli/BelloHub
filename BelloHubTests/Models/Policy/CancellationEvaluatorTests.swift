//
//  CancellationEvaluatorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CancellationEvaluator")
struct CancellationEvaluatorTests {
    private let startsAt = TestClock.date("2026-10-15 15:00")
    private let standard = CancellationPolicy.standard

    @Test("A late cancellation is one made inside the free window")
    func lateCancellation() {
        let early = startsAt.addingTimeInterval(-25 * 3_600)
        let late = startsAt.addingTimeInterval(-23 * 3_600)

        #expect(!CancellationEvaluator.isLateCancellation(policy: standard, startsAt: startsAt, cancelledAt: early))
        #expect(CancellationEvaluator.isLateCancellation(policy: standard, startsAt: startsAt, cancelledAt: late))
    }

    @Test("The prototype's defaults are 24 hours, two reschedules, cancelling allowed with a warning, 15 minutes")
    func standardPolicy() {
        #expect(standard.freeWindowHours == 24)
        #expect(standard.maxReschedules == 2)
        #expect(standard.afterWindowCancel == .allow)
        #expect(standard.graceMinutes == 15)
        #expect(CancellationPolicy.graceRange.contains(standard.graceMinutes))
    }
}
