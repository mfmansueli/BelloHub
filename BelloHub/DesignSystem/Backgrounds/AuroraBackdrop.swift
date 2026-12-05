//
//  AuroraBackdrop.swift
//  BelloHub
//

import SwiftUI

/// A soft aurora of the brand's colors (orange, pink, violet) that drifts slowly behind a hero, and fades out toward
/// its bottom so it never ends in a hard edge (D178, Plan's hero and the welcome). Each cloud is a radial gradient
/// drawn in one `Canvas`, which costs nothing per frame where a blur would. It moves through `AmbientTimeline`, so it
/// is still with Reduce Motion, in Low Power Mode, in UI tests and in pictures. Decorative: no touch, no VoiceOver.
struct AuroraBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast

    /// One cloud: where it rests (in the frame's size), its diameter (in the frame's width), where its drift takes it
    /// and how much it grows on the way, and how long its round takes (in `Motion.Effect.auroraRound`).
    private struct Cloud {
        let center: UnitPoint
        let diameter: CGFloat
        let drift: CGSize
        let growth: CGFloat
        let round: TimeInterval
    }

    private static let clouds = [
        Cloud(center: UnitPoint(x: 0.42, y: 0.40), diameter: 0.66, drift: CGSize(width: 40, height: 20), growth: 0.15,
              round: 1),
        Cloud(center: UnitPoint(x: 0.70, y: 0.50), diameter: 0.52, drift: CGSize(width: -50, height: 10), growth: -0.1,
              round: 1.2),
        Cloud(center: UnitPoint(x: 0.24, y: 0.60), diameter: 0.50, drift: CGSize(width: 30, height: -20), growth: 0.2,
              round: 1.4)
    ]

    /// Where the fade toward the bottom begins, in the frame's height.
    private static let fadeStart = 0.55

    var body: some View {
        let opacities = ProPalette.auroraOpacities(
            isDark: colorScheme == .dark, isIncreasedContrast: contrast == .increased
        )
        AmbientTimeline { elapsed in
            Canvas { context, size in
                for (index, cloud) in Self.clouds.enumerated() {
                    let phase = Motion.Effect.swing(elapsed, period: Motion.Effect.auroraRound * cloud.round)
                    let radius = size.width * cloud.diameter * (1 + cloud.growth * phase) / 2
                    let center = CGPoint(
                        x: size.width * cloud.center.x + cloud.drift.width * phase,
                        y: size.height * cloud.center.y + cloud.drift.height * phase
                    )
                    let color = ProPalette.auroraColors[index]
                    let peak = opacities[index]
                    context.fill(
                        Path(CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                        with: .radialGradient(
                            Gradient(stops: [
                                .init(color: color.opacity(peak), location: 0),
                                .init(color: color.opacity(peak * 0.55), location: 0.45),
                                .init(color: color.opacity(0), location: 1)
                            ]),
                            center: center, startRadius: 0, endRadius: radius
                        )
                    )
                }
            }
        }
        .mask {
            LinearGradient(
                stops: [.init(color: .black, location: Self.fadeStart), .init(color: .clear, location: 1)],
                startPoint: .top, endPoint: .bottom
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    AuroraBackdrop()
        .frame(height: 260)
        .background(Palette.bg)
}
