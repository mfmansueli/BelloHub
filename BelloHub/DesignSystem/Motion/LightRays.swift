//
//  LightRays.swift
//  BelloHub
//

import SwiftUI

/// Soft rays of light that turn slowly behind a celebrated picture (D178: the icon of the welcome to Pro), fading out
/// toward their ends. Drawn in one `Canvas` of `diameter`; they turn through `AmbientTimeline` and stand still with
/// Reduce Motion, in Low Power Mode, in UI tests and in pictures. Decorative: no touch, no VoiceOver.
struct LightRays: View {
    var diameter: CGFloat = 420

    /// How many rays, and how wide each one is.
    private static let count = 16
    private static let rayAngle = Angle.degrees(8)

    var body: some View {
        AmbientTimeline { elapsed in
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2
                context.translateBy(x: center.x, y: center.y)
                context.rotate(by: .degrees(360 * Motion.Effect.cycle(elapsed, period: Motion.Effect.raysTurn)))
                for index in 0..<Self.count {
                    let start = Angle.degrees(360 / Double(Self.count) * Double(index))
                    var ray = Path()
                    ray.move(to: .zero)
                    ray.addArc(center: .zero, radius: radius, startAngle: start, endAngle: start + Self.rayAngle,
                               clockwise: false)
                    ray.closeSubpath()
                    context.fill(ray, with: .color(ProPalette.rays))
                }
            }
        }
        .frame(width: diameter, height: diameter)
        .mask {
            RadialGradient(colors: [.black, .clear], center: .center, startRadius: 0, endRadius: diameter / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    LightRays()
        .background(Palette.bg)
}
