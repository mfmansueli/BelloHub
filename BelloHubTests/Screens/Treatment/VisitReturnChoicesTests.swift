//
//  VisitReturnChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("VisitReturnChoices")
struct VisitReturnChoicesTests {
    @Test("One, two, three, four, six and eight weeks")
    func usual() {
        #expect(VisitReturnChoices.weeks(serviceWeeks: 4) == [1, 2, 3, 4, 6, 8])
        #expect(VisitReturnChoices.weeks(serviceWeeks: 0) == [1, 2, 3, 4, 6, 8])
    }

    @Test("The service's own interval joins them, in order")
    func serviceInterval() {
        #expect(VisitReturnChoices.weeks(serviceWeeks: 5) == [1, 2, 3, 4, 5, 6, 8])
        #expect(VisitReturnChoices.weeks(serviceWeeks: 12) == [1, 2, 3, 4, 6, 8, 12])
    }
}
