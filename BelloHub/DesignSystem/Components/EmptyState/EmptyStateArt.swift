//
//  EmptyStateArt.swift
//  BelloHub
//

import SwiftUI

/// The brand art over an empty screen (MR-R9, CV-DO3): three soft orbs, orange, violet and pink, overlapping and
/// floating slowly in place (D161 E1). No symbol: the title under it says what is empty. Still where every decoration
/// is (`AmbientTimeline`): Reduce Motion, Low Power Mode, the app not active, pictures and UI tests.
struct EmptyStateArt: View {
    @Environment(\.colorScheme) private var colorScheme

    /// The canvas's art box (170 x 120 pt); each orb's diameter and where its center sits from the box's center.
    private static let height: CGFloat = 120

    var body: some View {
        AmbientTimeline { elapsed in
            ZStack {
                orb(EmptyArtPalette.orange, side: 86, part: .orange, elapsed: elapsed)
                    .directionalOffset(x: -24, y: -3)
                orb(EmptyArtPalette.violet, side: 70, part: .violet, elapsed: elapsed)
                    .directionalOffset(x: 26, y: -21)
                    .blendMode(lightens)
                orb(EmptyArtPalette.pink, side: 56, part: .pink, elapsed: elapsed)
                    .directionalOffset(x: 29, y: 24)
                    .blendMode(lightens)
            }
            .compositingGroup()
        }
        .frame(height: Self.height)
        .accessibilityHidden(true)
    }

    /// Where two orbs overlap the light adds up on the dark mist, as in the canvas; on the light page that would wash
    /// them out, so they simply lie one over the other.
    private var lightens: BlendMode { colorScheme == .dark ? .screen : .normal }

    /// A ball lit from its upper leading side: the gradient's center a third of the way in, its color reached at 70 %
    /// of the way to the far corner, the edge softened.
    private func orb(_ colors: EmptyArtPalette.Orb, side: CGFloat, part: EmptyArtDrift, elapsed: TimeInterval)
        -> some View {
        Circle()
            .fill(RadialGradient(
                colors: [colors.center, colors.edge], center: UnitPoint(x: 0.35, y: 0.35), startRadius: 0,
                endRadius: side * 0.64
            ))
            .frame(width: side, height: side)
            .blur(radius: 2)
            .opacity(0.9)
            .modifier(FloatingPart(part: part, elapsed: elapsed))
    }

    private struct FloatingPart: ViewModifier {
        let part: EmptyArtDrift
        let elapsed: TimeInterval

        func body(content: Content) -> some View {
            let pose = part.pose(at: elapsed)
            content
                .scaleEffect(pose.scale)
                .directionalOffset(x: pose.across, y: pose.down)
        }
    }
}

#if DEBUG
#Preview {
    EmptyStateArt().padding().background(Palette.bg)
}
#endif
