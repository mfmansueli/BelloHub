//
//  HealthFormsToUpdateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HealthFormsToUpdate")
struct HealthFormsToUpdateTests {
    @Test("Counts the clients whose last health form is older than the period; none and recent ones are not")
    func count() {
        let old = HealthFormsToUpdate.Client(forms: [makeHealthForm(signedAt: TestClock.days(-400))], papers: [])
        let recent = HealthFormsToUpdate.Client(forms: [makeHealthForm(signedAt: TestClock.days(-10))], papers: [])
        let renewedOnPaper = HealthFormsToUpdate.Client(
            forms: [makeHealthForm(signedAt: TestClock.days(-400))],
            papers: [makeConsentRecord(kind: .healthForm, daysAgo: 5)]
        )
        let none = HealthFormsToUpdate.Client(forms: [], papers: [])
        let found = HealthFormsToUpdate.count(
            [old, recent, renewedOnPaper, none], months: 6, now: TestClock.now,
            calendar: Calendar(identifier: .gregorian)
        )
        #expect(found == 1)
    }
}
