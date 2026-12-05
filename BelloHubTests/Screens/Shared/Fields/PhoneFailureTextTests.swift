//
//  PhoneFailureTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhoneFailureText")
struct PhoneFailureTextTests {
    private let english = Locale(identifier: "en")

    private func words(_ reason: PhoneFailureReason?, country: String? = nil) -> String? {
        PhoneFailureText.resource(reason, country: country, locale: english).map { String(localized: $0) }
    }

    @Test("Every reason has words of its own in the catalog, and none is none", arguments: PhoneFailureReason.allCases)
    func everyReason(reason: PhoneFailureReason) throws {
        let text = try #require(words(reason))
        #expect(!text.isEmpty && !text.hasPrefix("phone."), "the key is not in the catalog")
        #expect(words(nil) == nil)
    }

    @Test("Phone rules that could not be loaded never read as a wrong number")
    func engineMissing() {
        let missing = words(.engineUnavailable)
        for reason in PhoneFailureReason.allCases where reason != .engineUnavailable && reason != .needsData {
            #expect(words(reason) != missing)
        }
    }

    @Test("A number its country does not use names the country, and a Brazilian one is asked for the DDD")
    func country() {
        #expect(words(.invalidForCountry, country: "PT")?.contains("Portugal") == true)
        #expect(words(.invalidForCountry) != words(.invalidForCountry, country: "PT"))
        #expect(words(.incomplete, country: "BR")?.contains("DDD") == true)
        #expect(words(.incomplete, country: "PT")?.contains("DDD") == false)
    }
}
