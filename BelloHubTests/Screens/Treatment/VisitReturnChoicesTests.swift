//
//  VisitReturnChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitReturnChoices")
struct VisitReturnChoicesTests {
    @Test("Two, four, six and eight weeks")
    func usual() {
        #expect(VisitReturnChoices.chips(serviceWeeks: 4) == [2, 4, 6, 8])
        #expect(VisitReturnChoices.chips(serviceWeeks: 0) == [2, 4, 6, 8])
    }

    @Test("The service's own interval joins them, in order")
    func serviceInterval() {
        #expect(VisitReturnChoices.chips(serviceWeeks: 3) == [2, 3, 4, 6, 8])
        #expect(VisitReturnChoices.chips(serviceWeeks: 12) == [2, 4, 6, 8, 12])
    }
}
