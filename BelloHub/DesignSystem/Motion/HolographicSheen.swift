//
//  HolographicSheen.swift
//  BelloHub
//

import SwiftUI

/// A slow holographic sheen that slides over a card and back, like the foil of a member card (D178). A soft band of
/// peach, lilac and mint at most `ProPalette.holoOpacity` strong, so the card's words keep their contrast at its
/// brightest point (`ProContrastTests`). Only the band's offset changes. It rests near the card's edge with Reduce
/// Motion, in Low Power Mode, in UI tests and in pictures (`AmbientTimeline`). Decorative: no touch, no VoiceOver.
struct HolographicSheen<S: Shape>: ViewModifier {
    let shape: S

    /// The band is larger than the card, so its ends never show.
    private static var spread: CGFloat { 1.8 }

    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { proxy in
                AmbientTimeline { elapsed in
                    let shift = -0.3 + 0.6 * Motion.Effect.swing(elapsed, period: Motion.Effect.holo)
                    LinearGradient(stops: Self.stops, startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(width: proxy.size.width * Self.spread, height: proxy.size.height * Self.spread)
                        .offset(
                            x: proxy.size.width * (shift - (Self.spread - 1) / 2),
                            y: -proxy.size.height * (Self.spread - 1) / 2
                        )
                }
            }
            .clipShape(shape)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private static var stops: [Gradient.Stop] {
        let colors = ProPalette.holoColors
        let peak = ProPalette.holoOpacity
        return [
            .init(color: .clear, location: 0.35),
            .init(color: colors[0].opacity(peak), location: 0.45),
            .init(color: colors[1].opacity(peak * 0.82), location: 0.5),
            .init(color: colors[2].opacity(peak * 0.64), location: 0.55),
            .init(color: .clear, location: 0.65)
        ]
    }
}

extension View {
    /// A slow holographic sheen over this card (`HolographicSheen`).
    func holographicSheen(in shape: some Shape) -> some View {
        modifier(HolographicSheen(shape: shape))
    }
}
