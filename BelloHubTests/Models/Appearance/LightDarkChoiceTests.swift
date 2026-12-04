//
//  LightDarkChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LightDarkChoice")
struct LightDarkChoiceTests {
    @Test("Whoever never opens Appearance follows the iPhone")
    func defaultFollowsTheIPhone() {
        #expect(LightDarkChoice.standard == .system)
    }

    @Test("The stored values never change once shipped, in the order the screen lists them")
    func storedValuesAreStable() {
        #expect(LightDarkChoice.allCases.map(\.rawValue) == ["system", "light", "dark"])
        #expect(LightDarkChoice(rawValue: "dark") == .dark)
    }

    @Test("Each choice has its own title")
    func titlesAreDistinct() {
        let titles = LightDarkChoice.allCases.map(\.title.key)
        #expect(Set(titles).count == titles.count)
    }

    @Test("Both settings belong to the iPhone and stay when the account is deleted")
    func keysAreDeviceSettings() {
        #expect(!DefaultsKey.clearedOnAccountDeletion.contains(DefaultsKey.appearanceBackground))
        #expect(!DefaultsKey.clearedOnAccountDeletion.contains(DefaultsKey.appearanceLightDark))
        #expect(DefaultsKey.appearanceBackground != DefaultsKey.appearanceLightDark)
    }
}
