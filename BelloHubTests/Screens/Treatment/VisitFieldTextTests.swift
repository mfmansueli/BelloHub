//
//  VisitFieldTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitFieldText")
struct VisitFieldTextTests {
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "BRL"
    )

    private func makeField(
        _ input: TreatmentFormField.Input, role: TreatmentFormField.Role = .generic
    ) -> TreatmentFormField {
        TreatmentFormField(key: "field", name: "Field", input: input, role: role)
    }

    private func hint(_ field: TreatmentFormField, _ offers: VisitFieldText.Offers = .init()) -> String {
        VisitFieldText.hint(field, offers: offers, formatters: formatters, locale: Locale(identifier: "en"))
    }

    /// Her words in a row, each in its own direction marks (`BidiIsolate`), so they keep their order in Arabic.
    private func words(_ options: String...) -> String {
        options.map { "\u{2068}\($0)\u{2069}" }.joined(separator: ", ")
    }

    @Test("An empty field shows its first options, with dots only when there are more")
    func options() {
        let field = makeField(.choice([]))
        #expect(hint(field, .init(options: ["Dry", "Oily"])) == words("Dry", "Oily"))
        #expect(hint(field, .init(options: ["Dry", "Oily", "Mixed", "Thin"])) == words("Dry", "Oily", "Mixed") + "…")
        #expect(hint(makeField(.products), .init(products: ["Serum"])) == words("Serum"))
    }

    @Test("A written field shows its quick answers, and the notes say only she sees them")
    func written() {
        #expect(hint(makeField(.text), .init(tags: ["Peel", "LED"])) == words("Peel", "LED"))
        #expect(hint(makeField(.text)) != hint(makeField(.text, role: .notes)))
        #expect(hint(makeField(.text, role: .notes), .init(tags: ["Calm"])) == hint(makeField(.text, role: .notes)))
    }

    @Test("The unit of a number is part of its name")
    func name() {
        #expect(VisitFieldText.name(makeField(.number(unit: "%"))) == "Field (%)")
        #expect(VisitFieldText.name(makeField(.number(unit: nil))) == "Field")
    }
}
