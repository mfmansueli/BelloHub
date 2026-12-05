//
//  AppearanceRuleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

@Suite("AppearanceRule")
struct AppearanceRuleTests {
    @Test("Same as iPhone asks for no scheme; Light and Dark ask for theirs")
    func colorSchemeFollowsTheChoice() {
        #expect(AppearanceRule.colorScheme(for: .system) == nil)
        #expect(AppearanceRule.colorScheme(for: .light) == .light)
        #expect(AppearanceRule.colorScheme(for: .dark) == .dark)
    }

    @Test("The screenshot switch -uiDark wins over every choice", arguments: LightDarkChoice.allCases)
    func forcedDarkWins(choice: LightDarkChoice) {
        #expect(AppearanceRule.colorScheme(for: choice, forcesDark: true) == .dark)
    }

    @Test("More's line names the background, then light or dark")
    func summaryJoinsBothChoices() {
        let english = Locale(identifier: "en")
        let standard = AppearanceRule.summary(background: .mist, lightDark: .system, locale: english)
        #expect(standard == "Mist · Same as iPhone")
        #expect(AppearanceRule.summary(background: .plain, lightDark: .dark, locale: english) == "Plain · Dark")
    }

    @Test("More's line is in her language")
    func summaryIsLocalized() {
        let portuguese = Locale(identifier: "pt-BR")
        #expect(AppearanceRule.summary(background: .plain, lightDark: .light, locale: portuguese) == "Liso · Claro")
    }
}
