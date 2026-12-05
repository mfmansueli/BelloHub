//
//  FormNumberReaderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The test on the iPhone reads a number exactly as the client's page (web/src/routes/form/customForm.ts).
@Suite("FormNumberReader")
struct FormNumberReaderTests {
    struct Typed: Sendable, CustomTestStringConvertible {
        let text: String
        let locale: String
        let value: Double?

        var testDescription: String { "\(text) in \(locale)" }
    }

    static let typed = [
        Typed(text: "1.500", locale: "pt_BR", value: 1_500),
        Typed(text: "1.500", locale: "en_US", value: 1.5),
        Typed(text: "1,500", locale: "en_US", value: 1_500),
        Typed(text: "1,500", locale: "pt_BR", value: 1.5),
        Typed(text: "1.234,5", locale: "en_US", value: 1_234.5),
        Typed(text: "1,234.5", locale: "pt_BR", value: 1_234.5),
        Typed(text: "1.234.567", locale: "pt_BR", value: 1_234_567),
        Typed(text: "12.34.5", locale: "en_US", value: nil),
        Typed(text: "5.", locale: "en_US", value: 5),
        Typed(text: ".5", locale: "en_US", value: 0.5),
        Typed(text: "\u{2212}3", locale: "en_US", value: -3),
        Typed(text: " 2 000 ", locale: "fr_FR", value: 2_000),
        Typed(text: "1'000", locale: "de_CH", value: 1_000),
        Typed(text: "\u{661}\u{662}", locale: "ar_SA", value: 12),
        Typed(text: "", locale: "en_US", value: nil),
        Typed(text: "many", locale: "en_US", value: nil),
        Typed(text: "5 ml", locale: "en_US", value: nil),
        Typed(text: "--5", locale: "en_US", value: nil)
    ]

    @Test("A number as the client types it", arguments: typed)
    func reads(_ typed: Typed) {
        #expect(FormNumberReader.read(typed.text, locale: Locale(identifier: typed.locale)) == typed.value)
    }
}
