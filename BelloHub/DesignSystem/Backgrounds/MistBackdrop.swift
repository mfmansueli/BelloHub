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
/// on it.
struct MistBackdrop: View {
    var pair: AvatarPalette?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        AmbientTimeline { elapsed in
            Canvas { context, size in
                draw(in: context, size: size, elapsed: elapsed)
            }
        }
        .background(Palette.bg)
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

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
