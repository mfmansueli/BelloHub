//
//  AddOnLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AddOnLine")
struct AddOnLineTests {
    private let locale = Locale(identifier: "en_US")
    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: TimeZone(identifier: "America/New_York") ?? .gmt, currencyCode: "USD")
    }

    @Test("An add-on reads its name, extra time, extra price and the services it shows with")
    func full() {
        let words = AddOnLine.words(
            name: "Henna", minutes: 15, price: 25, showsWith: ["Brows"], formatters: formatters, locale: locale
        )
        #expect(words.hasPrefix("Henna · +"))
        #expect(words.contains("+$25"))
        #expect(words.hasSuffix("with Brows"))
    }

    @Test("Without a price the price part is left out; without services it shows with every one")
    func minimal() {
        let parts = AddOnLine.details(minutes: 10, price: nil, showsWith: [], formatters: formatters, locale: locale)
        #expect(parts.count == 2)
        #expect(parts.last == "with every service")
    }

    @Test("A name not typed yet leaves no empty part")
    func noName() {
        let words = AddOnLine.words(name: "", minutes: 10, price: nil, showsWith: [], formatters: formatters, locale: locale)
        #expect(words.hasPrefix("+"))
    }
}
