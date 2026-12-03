//
//  PhoneCountryChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhoneCountryChoices")
struct PhoneCountryChoicesTests {
    private func choices(_ locale: String = "en", suggested: String? = "BR") -> [PhoneCountryChoices.Choice] {
        PhoneCountryChoices(
            countries: JSPhoneEngine.shared.countries(), suggested: suggested, locale: Locale(identifier: locale)
        ).choices
    }

    private func found(_ query: String, in locale: String = "en") -> Set<String> {
        Set(choices(locale).filter { PhoneCountryChoices.matches($0, query: query) }.map(\.id))
    }

    @Test("Every country of the engine is there once, the suggested one first and the rest by name")
    func order() {
        let all = choices()
        #expect(all.count == JSPhoneEngine.shared.countries().count && Set(all.map(\.id)).count == all.count)
        #expect(all.first?.id == "BR")
        #expect(all.dropFirst().first?.name == "Afghanistan")
        #expect(choices(suggested: nil).first?.id != "BR")
    }

    @Test("Names are the interface language's", arguments: [
        ("en", "Germany"), ("pt-BR", "Alemanha"), ("ar", "ألمانيا")
    ])
    func names(locale: String, germany: String) {
        #expect(choices(locale).first { $0.id == "DE" }?.name == germany)
    }

    @Test("A country is found by a word of its name, with or without accents, and by the start of its code")
    func search() {
        #expect(found("japao", in: "pt-BR") == ["JP"])
        #expect(found("+55") == ["BR"] && found("55") == ["BR"] && found("٥٥") == ["BR"])
        #expect(found("1").isSuperset(of: ["US", "CA"]))
        #expect(found("nothing like this").isEmpty)
    }
}
