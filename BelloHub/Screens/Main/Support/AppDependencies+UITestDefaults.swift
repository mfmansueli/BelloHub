//
//  AppDependencies+UITestDefaults.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension AppDependencies {
    /// The defaults of a UI-test launch: their own suite, emptied unless the test relaunches (`-uiKeepState`), with
    /// Appearance in the state the test asks for (`-uiBackground`, `-uiLightDark`, D172).
    static func uiTestDefaults(options: LaunchOptions) -> UserDefaults {
        let defaults = UserDefaults(suiteName: uiTestSuite) ?? .standard
        if !options.keepsState { defaults.removePersistentDomain(forName: uiTestSuite) }
        if let background = options.appearance.background {
            defaults.set(background, forKey: DefaultsKey.appearanceBackground)
        }
        if let lightDark = options.appearance.lightDark {
            defaults.set(lightDark, forKey: DefaultsKey.appearanceLightDark)
        }
        return defaults
    }
}
#endif
