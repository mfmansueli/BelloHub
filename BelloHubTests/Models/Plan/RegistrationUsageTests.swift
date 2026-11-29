//
//  RegistrationUsageTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("RegistrationUsage")
struct RegistrationUsageTests {
    private func makeUsage(_ used: Int, plan: Bool = false) -> RegistrationUsage {
        RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: plan))
    }

    @Test("A count that was read is known, even at 0, and never equals the unknown snapshot")
    func knownZeroIsNotUnknown() {
        let zero = makeUsage(0)
        #expect(zero.isKnown)
        #expect(!RegistrationUsage.unknown.isKnown)
        #expect(zero != .unknown, "a new account's read 0 must not read as 'nothing known yet'")
        #expect(zero.used == RegistrationUsage.unknown.used && zero.limit == RegistrationUsage.unknown.limit)
    }

    @Test("What is left never goes under 0, and the allowance is used from the limit on")
    func remaining() {
        #expect(makeUsage(0).remainingFree == 10)
        #expect(makeUsage(4).remainingFree == 6)
        #expect(makeUsage(10).remainingFree == 0 && makeUsage(10).isFreeAllowanceUsed)
        #expect(makeUsage(12).remainingFree == 0)
        #expect(!makeUsage(9).isFreeAllowanceUsed)
    }
}
