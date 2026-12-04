//
//  TwinklingSparkles.swift
//  BelloHub
//

import SwiftUI

/// A few small four-pointed stars that twinkle one after another around a hero's icon (D178). Drawn in one `Canvas`;
/// moved by `AmbientTimeline`. Still (each star softly lit) with Reduce Motion, in Low Power Mode, in UI tests and in
/// pictures. Decorative: no touch, no VoiceOver.
struct TwinklingSparkles: View {
    /// One star: where it is in the frame, and how late its twinkle starts.
    private struct Sparkle {
        let position: UnitPoint
        let delay: TimeInterval
    }

    private static let sparkles = [
        Sparkle(position: UnitPoint(x: 0.18, y: 0.30), delay: 0),
        Sparkle(position: UnitPoint(x: 0.82, y: 0.22), delay: 1.2),
        Sparkle(position: UnitPoint(x: 0.12, y: 0.70), delay: 2.1),
        Sparkle(position: UnitPoint(x: 0.88, y: 0.66), delay: 0.6),
        Sparkle(position: UnitPoint(x: 0.70, y: 0.10), delay: 1.7)
    ]

    /// The width of one star at its brightest.
    var side: CGFloat = 11

    @Environment(\.motionPolicy) private var policy
    @Environment(\.isStaticRendering) private var isStaticRendering

    /// How lit a still star is.
    private static let stillOpacity = 0.6

    var body: some View {
        AmbientTimeline { elapsed in
            Canvas { context, size in
                for sparkle in Self.sparkles {
                    let light = moves ? Self.twinkle(elapsed + sparkle.delay) : Self.stillOpacity
                    let star = side * (0.6 + 0.4 * light)
                    let center = CGPoint(x: size.width * sparkle.position.x, y: size.height * sparkle.position.y)
                    context.fill(
                        Self.star(center: center, side: star), with: .color(ProPalette.sparkle.opacity(light))
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var moves: Bool { policy.allowsAmbient && !isStaticRendering }

    /// 0 (out) to 1 (lit) and back to 0 over one `Motion.Effect.twinkle`.
    static func twinkle(_ elapsed: TimeInterval) -> Double {
        sin(.pi * Motion.Effect.cycle(elapsed, period: Motion.Effect.twinkle))
    }

    /// A four-pointed star, its points `side` apart.
    private static func star(center: CGPoint, side: CGFloat) -> Path {
        let outer = side / 2
        let inner = outer * 0.3
        var path = Path()
        for step in 0..<8 {
            let radius = step.isMultiple(of: 2) ? outer : inner
            let angle = Double(step) * .pi / 4 - .pi / 2
            let point = CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

#Preview {
    TwinklingSparkles()
        .frame(width: 300, height: 180)
        .background(Palette.bg)
}
