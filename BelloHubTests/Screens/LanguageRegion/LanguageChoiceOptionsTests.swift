//
//  LanguageChoiceOptionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LanguageChoiceOptions")
struct LanguageChoiceOptionsTests {
    @Test("Every localization is a row, by its own name")
    func everyLocalization() {
        let options = LanguageChoiceOptions.make(locale: Locale(identifier: "en"))
        #expect(options.map(\.id) == AppLocalization.allCases)
        #expect(options.map(\.title) == AppLocalization.allCases.map(\.nativeName))
    }

    @Test("The line under a language is its name in the app's language, and only when it reads differently")
    func translatedLine() {
        let english = Locale(identifier: "en")
        #expect(LanguageChoiceOptions.translated(.de, english) == "German")
        #expect(LanguageChoiceOptions.translated(.de, Locale(identifier: "de")) == nil)
    }

    @Test("The search finds a language by either line")
    func searchReadsBothLines() throws {
        let german = try #require(
            LanguageChoiceOptions.make(locale: Locale(identifier: "en")).first { $0.id == .de }
        )
        #expect(ChoiceSearch.matches([german.title, german.subtitle ?? ""], query: "germ"))
        #expect(ChoiceSearch.matches([german.title, german.subtitle ?? ""], query: "deutsch"))
    }
}
