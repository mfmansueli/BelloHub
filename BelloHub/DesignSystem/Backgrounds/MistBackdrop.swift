//
//  MistBackdrop.swift
//  BelloHub
//

import SwiftUI

/// The drifting mist (D164): four soft clouds that wander over the whole screen, slowly, and leave the plain page in
/// view. A client with no photo gets her own two colors (`pair`); with no client it is the brand's. One speed
/// (`Motion.mistRound`) and one opacity (`MistPalette.presence`) for the whole app. It stands still with Reduce Motion,
/// in Low Power Mode, while the app is not active and in pictures (`AmbientTimeline`).
///
/// It goes behind a whole screen: `.background { MistBackdrop() }`, with `.environment(\.isOnMist, true)` on what sits
/// on it. When she chose the plain page in Appearance (`allowsMist` false, D172) it draws only `Palette.bg`: one switch
/// for the whole app, no screen changes.
struct MistBackdrop: View {
    var pair: AvatarPalette?
    @Environment(\.allowsMist) private var allowsMist
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        page
            .background(Palette.bg)
            .ignoresSafeArea()
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            #if DEBUG
            .background { if allowsMist, LaunchOptions.current.appearance.marksMist { cloudsMarker } }
            #endif
    }

    @ViewBuilder
    private var page: some View {
        if allowsMist {
            AmbientTimeline { elapsed in
                Canvas { context, size in
                    draw(in: context, size: size, elapsed: elapsed)
                }
            }
        } else {
            Palette.bg
        }
    }

    #if DEBUG
    /// `-uiMarkMist`: an element a UI test can find while the clouds are drawn (`AppearanceUITests`). Only with the
    /// launch argument, so the accessibility audits never meet it.
    private var cloudsMarker: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: "mist"))
            .accessibilityIdentifier("mistBackdrop.clouds")
    }
    #endif

    private func draw(in context: GraphicsContext, size: CGSize, elapsed: TimeInterval) {
        let radius = MistDrift.diameter(in: size) / 2 * MistPalette.reach
        let colors = MistPalette.colors(for: pair)
        let opacities = MistPalette.opacities(
            isDark: colorScheme == .dark, isIncreasedContrast: contrast == .increased
        )
        for index in MistDrift.clouds.indices {
            var center = MistDrift.center(index, elapsed: elapsed, in: size)
            if layoutDirection == .rightToLeft { center.x = size.width - center.x }
            let frame = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            let gradient = Gradient(colors: MistPalette.edge.map { colors[index].opacity($0 * opacities[index]) })
            context.fill(
                Path(ellipseIn: frame),
                with: .radialGradient(gradient, center: center, startRadius: 0, endRadius: radius)
            )
        }
    }
}

#if DEBUG
#Preview("Brand") {
    MistBackdrop()
}

#Preview("A client's colors") {
    MistBackdrop(pair: .tealBlue)
}
#endif
