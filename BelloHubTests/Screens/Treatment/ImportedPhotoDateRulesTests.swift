//
//  ImportedPhotoDateRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ImportedPhotoDateRules")
struct ImportedPhotoDateRulesTests {
    private let now = TestClock.now

    private func takenAt(written: Date?, visit: Date, earlier: Int = 0) -> Date {
        ImportedPhotoDateRules.takenAt(
            written: written, visit: visit, earlier: earlier, now: now, calendar: Calendar(identifier: .gregorian)
        )
    }

    @Test("The day the picture says it was taken wins over today and over the visit")
    func written() {
        let taken = TestClock.days(-40)
        #expect(takenAt(written: taken, visit: now) == taken)
        #expect(takenAt(written: taken, visit: TestClock.days(-3)) == taken)
    }

    @Test("A picture that does not say, or says a day to come, belongs to its visit")
    func notWritten() {
        let visit = TestClock.days(-3)
        #expect(takenAt(written: nil, visit: visit) == visit)
        #expect(takenAt(written: TestClock.days(2), visit: visit) == visit)
        #expect(takenAt(written: nil, visit: now) == now)
        #expect(takenAt(written: nil, visit: TestClock.days(1)) == now, "never a day to come")
    }

    @Test("Photos of an earlier visit without a date stay in the order she added them")
    func order() {
        let visit = TestClock.days(-3)
        let dates = (0..<3).map { takenAt(written: nil, visit: visit, earlier: $0) }
        #expect(dates == dates.sorted() && Set(dates).count == 3)
    }
}
