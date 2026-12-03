//
//  MistPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the drifting mist (`MistBackdrop`): the brand's orange and teal here, and between them the client's
/// own pair (`AvatarPalette`, D159) or, with no client, the brand's violet and plum. Text on it is measured where all
/// the clouds meet at their peaks (`MistContrastTests`): `ink` and `coralText` on `.full`, `ink2` as well on
/// `.quiet`. `roseText` is never on a mist in light: it stays under 4.5:1 there.
enum MistPalette {
    /// How much of the clouds is seen.
    enum Strength: CaseIterable {
        /// A cover with no photo, where the words are `ink`.
        case full
        /// Behind an empty state, whose message is `ink2`.
        case quiet
    }

    static let orange = Color(light: 0xFFC4A8, dark: 0xB23A12)
    static let teal = Color(light: 0xB8ECE9, dark: 0x0E5A5C)
    /// The pair with no client to take it from.
    static let brandPair = AvatarPalette.plumViolet

    /// Peak opacity of the orange and of the pair.
    static func peak(_ strength: Strength, isIncreasedContrast: Bool) -> Double {
        if isIncreasedContrast { return 0.22 }
        return strength == .full ? 0.45 : 0.30
    }

    /// Peak opacity of the teal, the faintest cloud.
    static func tealPeak(_ strength: Strength, isIncreasedContrast: Bool) -> Double {
        if isIncreasedContrast { return 0.12 }
        return strength == .full ? 0.30 : 0.20
    }
}
