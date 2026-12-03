//
//  VisitAddOnsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitAddOns")
struct VisitAddOnsTests {
    private let english = Locale(identifier: "en")

    private func text(_ addOns: [String]?) -> String? {
        VisitAddOns.text(
            addOns, formatters: Formatters(locale: english, timeZone: .gmt, currencyCode: "USD"), locale: english
        )
    }

    @Test("A visit with no add-ons says nothing")
    func none() {
        #expect(text(nil) == nil && text([]) == nil)
    }

    @Test("Every add-on is named")
    func named() throws {
        let words = try #require(text(["LED mask", "Brow tint"]))
        #expect(words.hasPrefix("With") && words.contains("LED mask") && words.contains("Brow tint"))
    }
}
