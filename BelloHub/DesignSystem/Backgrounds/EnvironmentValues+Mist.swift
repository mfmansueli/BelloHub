//
//  EnvironmentValues+Mist.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// Whether the drifting mist is drawn at all. False when she chose the plain page in Appearance (D174): set once at
    /// the root, so every `MistBackdrop` draws only `Palette.bg` and `isOnMist` reads false everywhere, without
    /// touching the screens.
    @Entry var allowsMist = true

    /// What is drawn sits on the drifting mist (`MistBackdrop`): the accent of its links turns `roseDeepText`, which
    /// reads on the mist in light where `roseText` does not. A screen sets it where it draws the mist; it reads false
    /// while the mist is not allowed (`allowsMist`), so the words take the tokens measured on the plain page.
    var isOnMist: Bool {
        get { asksForMist && allowsMist }
        set { asksForMist = newValue }
    }

    /// What the screen said with `.environment(\.isOnMist, …)`. Read `isOnMist`, which also knows whether the mist
    /// is drawn.
    @Entry fileprivate var asksForMist = false
}
