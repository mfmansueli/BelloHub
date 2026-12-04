//
//  View+AppAppearance.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Her Appearance choices (D172) over a whole window: the plain page (`allowsMist`, which every `MistBackdrop` and
    /// every `isOnMist` reads) and light or dark (`preferredColorScheme`, which sheets and full-screen covers follow;
    /// the camera screens ask for dark themselves). It also makes `defaults` the store of every `@AppStorage` under it,
    /// so Appearance and More read the same values: the test suite in a UI-test launch, the app's defaults otherwise.
    func appAppearance(defaults: UserDefaults) -> some View {
        modifier(AppAppearance(defaults: defaults))
    }
}

private struct AppAppearance: ViewModifier {
    let defaults: UserDefaults
    @AppStorage private var background: BackgroundChoice
    @AppStorage private var lightDark: LightDarkChoice

    init(defaults: UserDefaults) {
        self.defaults = defaults
        _background = AppStorage(wrappedValue: .standard, DefaultsKey.appearanceBackground, store: defaults)
        _lightDark = AppStorage(wrappedValue: .standard, DefaultsKey.appearanceLightDark, store: defaults)
    }

    func body(content: Content) -> some View {
        content
            .environment(\.allowsMist, background.showsMist)
            .defaultAppStorage(defaults)
            .preferredColorScheme(AppearanceRule.colorScheme(for: lightDark, forcesDark: forcesDark))
    }

    /// `-uiDark` keeps running the whole app dark for screenshots, whatever is stored.
    private var forcesDark: Bool {
        #if DEBUG
        LaunchOptions.current.uiDark
        #else
        false
        #endif
    }
}
