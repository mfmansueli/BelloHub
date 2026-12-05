//
//  ProductDoseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ProductDose")
struct ProductDoseTests {
    private let english = Locale(identifier: "en_US")
    private let portuguese = Locale(identifier: "pt_BR")

    @Test("An amount is written after the product's name and reads back the same", arguments: ["en_US", "pt_BR", "ar"])
    func roundTrip(id: String) {
        let dose = ProductDose(name: "Calming serum", amount: Decimal(string: "2.5"), unit: "ml")
        let text = dose.text(locale: Locale(identifier: id))
        #expect(ProductDose.parse(text, known: ["Calming serum"]) == dose)
    }

    @Test("No amount leaves only the name")
    func noAmount() {
        #expect(ProductDose(name: "Serum").text(locale: english) == "Serum")
        #expect(ProductDose(name: "Serum", amount: 0, unit: "ml").text(locale: english) == "Serum")
        #expect(ProductDose(name: "Serum", amount: 5, unit: "ml").text(locale: portuguese) == "Serum, 5 ml")
    }

    @Test("One of her products that ends like an amount is a name, not an amount")
    func nameThatLooksLikeAnAmount() {
        #expect(ProductDose.parse("Mask, 10 g", known: ["Mask, 10 g"]) == ProductDose(name: "Mask, 10 g"))
    }

    @Test("Words with a comma and no number are a name")
    func words() {
        #expect(ProductDose.parse("Serum, morning", known: []) == ProductDose(name: "Serum, morning"))
    }

    @Test("More starts at one; less goes to a half and then to none")
    func steps() {
        #expect(ProductDose(name: "a").more == 1)
        #expect(ProductDose(name: "a", amount: 1, unit: "ml").more == 2)
        #expect(ProductDose(name: "a", amount: 1, unit: "ml").less == Decimal(string: "0.5"))
        #expect(ProductDose(name: "a", amount: Decimal(string: "0.5"), unit: "ml").less == nil)
    }

    @Test("A touch on a chosen product takes it out with its amount")
    func toggling() {
        #expect(ProductDose.toggling("Serum", in: ["Serum, 5 ml", "Mask"], known: ["Serum", "Mask"]) == ["Mask"])
        #expect(ProductDose.toggling("Serum", in: ["Mask"], known: ["Serum", "Mask"]) == ["Mask", "Serum"])
    }

    @Test("Only the product she changed gets the new amount")
    func replacing() {
        let items = ProductDose.replacing(
            ProductDose(name: "Serum", amount: 6, unit: "ml"), in: ["Serum, 5 ml", "Mask"], known: ["Serum", "Mask"],
            locale: english
        )
        #expect(items == ["Serum, 6 ml", "Mask"])
        #expect(ProductDose.names(items, known: ["Serum", "Mask"]) == ["Serum", "Mask"])
    }

    @Test("A deleted product leaves the answer with its amount, and a renamed one keeps it")
    func editsOfHerList() {
        #expect(TreatmentOptionEdits.removing("Serum", from: "Serum, 5 ml\nMask", input: .products) == "Mask")
        #expect(TreatmentOptionEdits.renaming("Serum", to: "Calm", in: "Serum, 5 ml\nMask", input: .products)
            == "Calm, 5 ml\nMask")
    }
}
