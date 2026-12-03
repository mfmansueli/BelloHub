//
//  MistBackdrop.swift
//  BelloHub
//

import SwiftUI

/// The drifting mist (D161): four soft clouds that wander slowly over the page color. A client with no photo gets her
/// own two colors (`pair`), so her cover is hers; with no client it is the brand's. Its one speed is
/// `Motion.mistOneWay`. It stands still with Reduce Motion, in Low Power Mode, while the app is not active and in
/// pictures (`AmbientTimeline`).
///
/// Radial gradients and not blurred circles: a blur is drawn again in every frame and costs the battery for the same
/// look.
struct MistBackdrop: View {
    var pair = MistPalette.brandPair
    var strength = MistPalette.Strength.full
    /// The part of the height, from the bottom, over which the mist melts into the page.
    var fade: CGFloat = 0.45
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        AmbientTimeline { elapsed in
            Canvas { context, size in
                draw(in: context, size: size, elapsed: elapsed)
            }
        }
        .mask {
            LinearGradient(
                stops: [.init(color: .black, location: 0), .init(color: .black, location: 1 - fade),
                        .init(color: .clear, location: 1)],
                startPoint: .top, endPoint: .bottom
            )
        }
        .background(Palette.bg)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func draw(in context: GraphicsContext, size: CGSize, elapsed: TimeInterval) {
        for index in MistDrift.clouds.indices {
            let drift = MistDrift(index, elapsed: elapsed, in: size)
            let radius = MistDrift.clouds[index].diameter * size.width / 2 * drift.scale
            let across = layoutDirection == .rightToLeft ? size.width - drift.center.x : drift.center.x
            let center = CGPoint(x: across, y: drift.center.y)
            let frame = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            context.fill(
                Path(ellipseIn: frame),
                with: .radialGradient(
                    Gradient(colors: [color(index), color(index).opacity(0)]),
                    center: center, startRadius: 0, endRadius: radius
                )
            )
        }
    }

    private func color(_ index: Int) -> Color {
        let isIncreased = contrast == .increased
        let peak = MistPalette.peak(strength, isIncreasedContrast: isIncreased)
        switch index {
        case 0: return MistPalette.orange.opacity(peak)
        case 1: return pair.start.opacity(peak)
        case 2: return pair.end.opacity(peak)
        default: return MistPalette.teal.opacity(MistPalette.tealPeak(strength, isIncreasedContrast: isIncreased))
        }
    }
}

#if DEBUG
#Preview("Full") {
    MistBackdrop(pair: .violetBlue).ignoresSafeArea()
}

#Preview("Quiet") {
    MistBackdrop(strength: .quiet).ignoresSafeArea()
}
#endif
