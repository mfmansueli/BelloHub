//
//  ConsentGuardianRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D17, 12.3: who signs for someone under 18.
@Suite("ConsentGuardianRules")
struct ConsentGuardianRulesTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    @Test("Under 18 until the 18th birthday; unknown without a birth year")
    func minor() {
        let birthday = Birthday(month: 3, day: 10, year: 2009)
        #expect(ConsentGuardianRules.isMinor(birthday, on: date(2027, 3, 9), calendar: calendar) == true)
        #expect(ConsentGuardianRules.isMinor(birthday, on: date(2027, 3, 10), calendar: calendar) == false)
        let noYear = Birthday(month: 3, day: 10)
        #expect(ConsentGuardianRules.isMinor(noYear, on: date(2027, 1, 1), calendar: calendar) == nil)
        #expect(ConsentGuardianRules.isMinor(nil, on: date(2027, 1, 1), calendar: calendar) == nil)
    }

    @Test("The signer line names the guardian and relation for a minor, the client for her own, nothing for paper")
    func signerLine() {
        let english = Locale(identifier: "en")
        var record = ConsentRecord(
            id: makeID(1), clientID: makeID(2), kind: .treatment, isSigned: true, signedAt: formsNow,
            createdAt: formsNow, source: .link, signedName: "Marina Costa"
        )
        #expect(ConsentGuardianRules.signerLine(record, locale: english)?.contains("Marina Costa") == true)
        record.guardian = ConsentGuardian(name: "Ana Souza", relation: .mother)
        let guardian = ConsentGuardianRules.signerLine(record, locale: english) ?? ""
        #expect(guardian.contains("Ana Souza") && !guardian.contains("Marina"))
        record.source = .paper
        #expect(ConsentGuardianRules.signerLine(record, locale: english) == nil)
    }
}
