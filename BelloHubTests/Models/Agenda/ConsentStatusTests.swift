//
//  ConsentStatusTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ConsentStatus")
struct ConsentStatusTests {
    @Test("No consent record and no link waiting is none")
    func none() {
        #expect(ConsentStatus.make(consents: []) == .none)
        #expect(ConsentStatus.make(consents: [makeConsentRecord(kind: .healthForm, daysAgo: 1)]) == .none)
    }

    @Test("The latest signature wins over what waits")
    func signed() {
        let old = makeConsentRecord(daysAgo: 30)
        let new = makeConsentRecord(daysAgo: 2)
        let unsigned = makeConsentRecord(isSigned: false, daysAgo: 1)
        #expect(ConsentStatus.make(consents: [old, unsigned, new]) == .signed(TestClock.days(-2)))
        #expect(ConsentStatus.make(consents: [new]).signedAt == TestClock.days(-2))
    }

    @Test("A paper not signed yet, or a consent link not answered, waits since the oldest")
    func waiting() {
        let unsigned = makeConsentRecord(isSigned: false, daysAgo: 3)
        #expect(ConsentStatus.make(consents: [unsigned]) == .waiting(since: TestClock.days(-3)))
        #expect(ConsentStatus.make(consents: [], waitingLinks: [TestClock.days(-1), TestClock.days(-5)])
            == .waiting(since: TestClock.days(-5)))
        #expect(ConsentStatus.make(consents: [unsigned]).signedAt == nil)
    }
}
