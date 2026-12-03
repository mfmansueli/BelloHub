//
//  MistPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the drifting mist (`MistBackdrop`, D164): the brand's orange and teal here, and between them the
/// client's own pair (`AvatarPalette`, D159) or, with no client, the brand's violet and plum.
///
/// Words on it are measured over a whole round, where the clouds meet (`MistContrastTests`): `ink`, `ink2`, `coralText`
/// and `roseDeepText` read everywhere. `roseText` stays under 4.5:1 in light, so what she can tap turns
/// `roseDeepText` on a mist (`isOnMist`).
enum MistPalette {
    static let orange = Color(light: 0xFFD2BD, dark: 0xB23A12)
    static let violet = Color(light: 0xE2D5FF, dark: 0x5A2E9C)
    static let plum = Color(light: 0xFFDCEC, dark: 0x7E2465)
    static let teal = Color(light: 0xCBEDEA, dark: 0x0E5A5C)

    /// The one opacity: how much of the mist is seen, where 1 is the drawing. Every cloud follows it.
    static let presence = 1.0
    /// With Increase Contrast half of it, so the stronger text reaches 7:1.
    static let increasedPresence = 0.5

    /// The colors of the four clouds, in `MistDrift.clouds`' order.
    static func colors(for pair: AvatarPalette?) -> [Color] {
        [orange, pair?.start ?? violet, pair?.end ?? plum, teal]
    }

    /// The opacity of each cloud where it is strongest, before its soft edge.
    static func opacities(isDark: Bool, isIncreasedContrast: Bool) -> [Double] {
        let drawn = isDark ? [0.34, 0.34, 0.28, 0.36] : [0.62, 0.62, 0.62, 0.62]
        return drawn.map { $0 * (isIncreasedContrast ? increasedPresence : presence) }
    }

    /// How much of a cloud is seen from its center (first) to its end (last): a disc of the cloud's diameter softened
    /// by the drawing's blur, which a radial gradient draws at no cost where a blur would run in every frame.
    static let edge = [0.867, 0.839, 0.754, 0.620, 0.457, 0.296, 0.165, 0.078, 0.031, 0.010, 0]
    /// Where that softness ends, in radii of the cloud.
    static let reach: CGFloat = 2.3

    /// How much of a cloud is seen at `distance` from its center, 0 to 1.
    static func coverage(at distance: CGFloat, radius: CGFloat) -> Double {
        let place = Double(distance / (radius * reach)) * Double(edge.count - 1)
        guard place < Double(edge.count - 1) else { return 0 }
        let index = Int(place)
        return edge[index] + (edge[index + 1] - edge[index]) * (place - Double(index))
    }
}
