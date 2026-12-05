//
//  NumberStepsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("NumberSteps")
struct NumberStepsTests {
    @Test("One more and one less, never under zero, from empty or from words")
    func steps() {
        let english = Locale(identifier: "en_US")
        #expect(NumberSteps.stepped("8", by: 1, locale: english) == "9")
        #expect(NumberSteps.stepped("", by: 1, locale: english) == "1")
        #expect(NumberSteps.stepped("0", by: -1, locale: english) == "0")
        #expect(NumberSteps.stepped("about ten", by: 1, locale: english) == "1")
    }

    @Test("Her decimal separator stays")
    func separator() {
        #expect(NumberSteps.stepped("2,5", by: 1, locale: Locale(identifier: "pt_BR")) == "3,5")
    }
}
