//
//  GlossSweep.swift
//  BelloHub
//

import SwiftUI

/// A light gloss that crosses a picture now and then, like light on a glazed tile (D178: the brand icon on Plan's
/// hero and on the member card). It rests out of sight for most of `Motion.Effect.gloss` and crosses in its last
/// part. Drawn in one `Canvas`, clipped to `shape`; nothing at rest, and never with Reduce Motion, in Low Power Mode,
/// in UI tests or in pictures (`AmbientTimeline`). Decorative: no touch, no VoiceOver.
struct GlossSweep<S: Shape>: ViewModifier {
    let shape: S

    /// The band's width in the picture's widths, its tilt, and how white its middle is.
    private static var width: CGFloat { 0.4 }
    private static var tilt: Angle { .degrees(18) }
    private static var peakOpacity: Double { 0.45 }

    func body(content: Content) -> some View {
        content.overlay {
            AmbientTimeline { elapsed in
                Canvas { context, size in
                    guard let progress = Self.progress(elapsed) else { return }
                    let band = size.width * Self.width
                    let center = -band + (size.width + band * 2) * progress
                    context.translateBy(x: center, y: size.height / 2)
                    context.rotate(by: Self.tilt)
                    context.fill(
                        Path(CGRect(x: -band / 2, y: -size.height, width: band, height: size.height * 2)),
                        with: .linearGradient(
                            Gradient(colors: [.white.opacity(0), .white.opacity(Self.peakOpacity), .white.opacity(0)]),
                            startPoint: CGPoint(x: -band / 2, y: 0), endPoint: CGPoint(x: band / 2, y: 0)
                        )
                    )
                }
            }
            .clipShape(shape)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// How far the current crossing is, 0 to 1, or nil while the gloss rests.
    static func progress(_ elapsed: TimeInterval) -> CGFloat? {
        let place = Motion.Effect.cycle(elapsed, period: Motion.Effect.gloss)
        let start = 1 - Motion.Effect.glossCrossing
        guard place > start else { return nil }
        return CGFloat((place - start) / Motion.Effect.glossCrossing)
    }
}

extension View {
    /// A gloss that crosses this picture now and then (`GlossSweep`).
    func glossSweep(in shape: some Shape) -> some View {
        modifier(GlossSweep(shape: shape))
    }
}
