//
//  HeroCard.swift
//  BelloHub
//

import SwiftUI

/// The one memorable card of a key screen: radius 30, `HeroSurface` (blue to purple in light,
/// graphite in dark), glow, elevation e2.
/// Content is the caller's; use `HeroPalette` colors for text on it. One per screen. `showsSheen` and `padding` are for
/// a screen that must fit on one page (Plan): no sheen when another element shines, a tighter inset on a small iPhone.
struct HeroCard<Content: View>: View {
    var isAnimated = false
    var showsSheen = true
    var padding = Spacing.lg
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            // The glows are offset past the card's edges and clipping does not limit hit testing: without this the
            // invisible part of the top glow took the taps of whatever sat just above the card (Home's "Register
            // visit" did nothing). The surface is decoration; only the content takes touches.
            .background { HeroSurface(isAnimated: isAnimated, showsSheen: showsSheen).allowsHitTesting(false) }
            .clipShape(RoundedRectangle(cornerRadius: Radius.hero, style: .continuous))
            .belloElevation(.e2, cornerRadius: Radius.hero)
    }
}
