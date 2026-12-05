//
//  AppearanceRule.swift
//  BelloHub
//

import SwiftUI

/// What her Appearance choices (D174) mean for the app, in one place: the color scheme the root asks for and the words
/// under More's row.
enum AppearanceRule {
    /// The scheme the root asks iOS for: none for "Same as iPhone", so iOS decides. `forcesDark` is the UI-test
    /// screenshot switch (`-uiDark`), which wins over her choice.
    static func colorScheme(for choice: LightDarkChoice, forcesDark: Bool = false) -> ColorScheme? {
        if forcesDark { return .dark }
        switch choice {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// "Mist · Same as iPhone": what is chosen, under the Appearance row of More.
    static func summary(background: BackgroundChoice, lightDark: LightDarkChoice, locale: Locale) -> String {
        [background.title, lightDark.title].map { $0.resolved(in: locale) }.joined(separator: " · ")
    }
}
