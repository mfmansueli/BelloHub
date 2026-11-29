//
//  CountRingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@MainActor
@Suite("CountRing")
struct CountRingTests {
    @Test("The arc follows the count, clamped to an empty and a full ring")
    func fraction() {
        #expect(CountRing.fraction(count: 10, total: 10) == 1)
        #expect(CountRing.fraction(count: 6, total: 10) == 0.6)
        #expect(CountRing.fraction(count: 0, total: 10) == 0)
        #expect(CountRing.fraction(count: 12, total: 10) == 1)
        #expect(CountRing.fraction(count: -1, total: 10) == 0)
        #expect(CountRing.fraction(count: 3, total: 0) == 0, "no total, no arc")
    }
}
