//
//  RegionPhraseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RegionPhrase")
struct RegionPhraseTests {
    @Test("Every business country has its words in a sentence, in every language", arguments: AppLocalization.allCases)
    func everyCountry(localization: AppLocalization) throws {
        for preset in try RegionCatalog.loadBundled().presets {
            let text = RegionPhrase.text(for: preset.code, locale: localization.locale)
            #expect(!text.isEmpty && !text.contains("regionPhrase"), "\(preset.code) \(localization.rawValue)")
        }
    }

    @Test("The article comes with the country")
    func articles() {
        #expect(RegionPhrase.text(for: "US", locale: AppLocalization.en.locale) == "the United States")
        #expect(RegionPhrase.text(for: "BR", locale: AppLocalization.ptBR.locale) == "o Brasil")
        #expect(RegionPhrase.text(for: "US", locale: AppLocalization.ptBR.locale) == "os Estados Unidos")
        #expect(RegionPhrase.text(for: "BR", locale: AppLocalization.en.locale) == "Brazil")
    }

    @Test("A country without words of ours reads the system's name")
    func unknownCountry() {
        #expect(RegionPhrase.text(for: "NL", locale: AppLocalization.en.locale) == "Netherlands")
    }

    @Test("The line under the title reads as the two approved boards")
    func subtitles() {
        #expect(subtitle("US", .en) == "Suggestions for the United States. Choose and edit yours.")
        #expect(subtitle("BR", .ptBR) == "Sugestões para o Brasil. Escolha e mude à vontade.")
    }

    private func subtitle(_ region: String, _ localization: AppLocalization) -> String {
        let country = RegionPhrase.text(for: region, locale: localization.locale)
        return LocalizedStringResource("onb.services.subtitle \(country)").resolved(in: localization.locale)
    }
}
