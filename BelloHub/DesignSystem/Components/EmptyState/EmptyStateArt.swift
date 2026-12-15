//
//  EmptyStateArt.swift
//  BelloHub
//

import SwiftUI

/// The brand's composed shapes over an empty list, floating slowly in place (D161 E1). Still where every decoration is
/// (`AmbientTimeline`): Reduce Motion, Low Power Mode, the app not active, pictures and UI tests.
struct EmptyStateArt: View {
    let icon: Icon

    var body: some View {
        AmbientTimeline { elapsed in
            ZStack {
                Circle().fill(Palette.roseFill).frame(width: 84, height: 84)
                    .modifier(FloatingPart(part: .circle, elapsed: elapsed))
                    .directionalOffset(x: -18, y: 6)
                Circle().fill(Palette.sageFill).frame(width: 64, height: 64)
                    .modifier(FloatingPart(part: .smallCircle, elapsed: elapsed))
                    .directionalOffset(x: 22, y: -8)
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .fill(Palette.peachFill).frame(width: 56, height: 56)
                    .modifier(FloatingPart(part: .tile, elapsed: elapsed))
                    .directionalOffset(x: 4, y: 20)
                Image(icon: icon)
                    .iconFont(26, weight: .medium)
                    .foregroundStyle(Palette.roseDeepText)
                    .modifier(FloatingPart(part: .symbol, elapsed: elapsed))
            }
        }
        .frame(height: 110)
        .accessibilityHidden(true)
    }

    private struct FloatingPart: ViewModifier {
        let part: EmptyArtDrift
        let elapsed: TimeInterval

        func body(content: Content) -> some View {
            let pose = part.pose(at: elapsed)
            content
                .scaleEffect(pose.scale)
                .rotationEffect(.degrees(pose.degrees))
                .directionalOffset(x: pose.across, y: pose.down)
        }
    }
}

#if DEBUG
#Preview {
    EmptyStateArt(icon: .camera).padding().background(Palette.bg)
}
#endif
