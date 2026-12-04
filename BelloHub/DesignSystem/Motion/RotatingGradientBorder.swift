//
//  RotatingGradientBorder.swift
//  BelloHub
//

import SwiftUI

/// The border of a chosen option: a gradient that turns slowly around it, with a soft glow behind (D178: the chosen
/// plan). Each color reads 3:1 on the option's surface, so the border is a visible edge at every moment. It turns
/// through `AmbientTimeline` (still with Reduce Motion, in Low Power Mode, in UI tests and in pictures); the glow is
/// drawn once and never moves. Off when `isActive` is false. Decorative: no touch, no VoiceOver.
struct RotatingGradientBorder<S: InsettableShape>: ViewModifier {
    let shape: S
    let colors: [Color]
    let glow: Color
    let isActive: Bool
    var lineWidth: CGFloat = 1.5

    /// How far the glow spreads around the shape.
    private static var glowRadius: CGFloat { 12 }

    func body(content: Content) -> some View {
        content
            .background {
                if isActive {
                    shape.fill(glow).blur(radius: Self.glowRadius)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .overlay {
                if isActive {
                    AmbientTimeline { elapsed in
                        shape.strokeBorder(
                            AngularGradient(
                                colors: colors + colors.prefix(1), center: .center,
                                angle: .degrees(360 * Motion.Effect.cycle(elapsed, period: Motion.Effect.borderTurn))
                            ),
                            lineWidth: lineWidth
                        )
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
    }
}

extension View {
    /// A slowly turning gradient border with a soft glow, while `isActive` (`RotatingGradientBorder`).
    func rotatingGradientBorder(
        in shape: some InsettableShape, colors: [Color] = ProPalette.borderColors, glow: Color = ProPalette.glow,
        isActive: Bool, lineWidth: CGFloat = 1.5
    ) -> some View {
        modifier(RotatingGradientBorder(shape: shape, colors: colors, glow: glow, isActive: isActive,
                                        lineWidth: lineWidth))
    }
}
