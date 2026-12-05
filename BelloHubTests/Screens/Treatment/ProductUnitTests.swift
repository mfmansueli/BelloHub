//
//  ProductUnitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ProductUnit")
struct ProductUnitTests {
    private let english = Locale(identifier: "en")
    private let portuguese = Locale(identifier: "pt-BR")

    @Test("One is a drop, two are drops, and back")
    func oneAndMany() {
        #expect(ProductUnit.word("drops", beside: 1, locale: english) == "drop")
        #expect(ProductUnit.word("drop", beside: 2, locale: english) == "drops")
        #expect(ProductUnit.word("gotas", beside: 1, locale: portuguese) == "gota")
        #expect(ProductUnit.word("gota", beside: 2, locale: portuguese) == "gotas")
    }

    @Test("A symbol has one form")
    func symbols() {
        for unit in [ProductUnit.milliliters, .grams] {
            #expect(unit.word(beside: 1, locale: english) == unit.word(beside: 3, locale: english))
        }
    }

    @Test("A word of another language stays as it was written")
    func otherWords() {
        #expect(ProductUnit.word("Tropfen", beside: 2, locale: english) == "Tropfen")
    }

    @Test("Every unit is one word in every language, so the amount reads back", arguments: [
        "en", "pt-BR", "pt-PT", "es", "es-MX", "it", "fr", "de", "tr", "id", "hi", "ar"
    ])
    func oneWord(id: String) {
        let locale = Locale(identifier: id)
        for unit in ProductUnit.allCases {
            for amount in [Decimal(1), 2] {
                let word = unit.word(beside: amount, locale: locale)
                #expect(!word.contains(" "))
                let text = ProductDose(name: "Serum", amount: amount, unit: word).text(locale: locale)
                #expect(ProductDose.parse(text, known: ["Serum"]).unit == word)
            }
        }
    }
}
