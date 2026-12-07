//
//  WelcomeLoopCompare.swift
//  BelloHub
//

import SwiftUI

/// The before and after of the illustrated cheek (D194), as the record's photo comparison shows it: before on the
/// leading side, after on the trailing side, a white divider with its knob between them, "Before" and "After" on opaque
/// labels and the "Illustration" tag, never text straight on the picture. The pictures mirror in right to left, with
/// the labels at their own ends.
struct WelcomeLoopCompare: View {
    /// Where the divider is, as a share of the width from the leading edge.
    let position: Double
    /// How much of the divider's line shows (it draws itself in).
    var lineScale = 1.0
    var labelsOpacity = 1.0
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                pictures(width: proxy.size.width)
                    .environment(\.layoutDirection, .leftToRight)
                    .scaleEffect(x: scale.isRightToLeft ? -1 : 1)
                if labelsOpacity > 0.001 { labels }
            }
        }
        .accessibilityHidden(true)
    }

    private func pictures(width: CGFloat) -> some View {
        let split = width * position
        return ZStack(alignment: .leading) {
            WelcomeLoopSkin(kind: .before)
            WelcomeLoopSkin(kind: .after)
                .mask(alignment: .leading) { Rectangle().padding(.leading, split) }
            divider
                .offset(x: split - scale(15))
        }
    }

    private var divider: some View {
        ZStack {
            Rectangle()
                .fill(WelcomeLoopPalette.divider)
                .frame(width: scale(2))
                .scaleEffect(y: lineScale)
                .shadow(color: WelcomeLoopPalette.tagShade, radius: scale(3))
            Image(icon: .slideBothWays)
                .font(WelcomeLoopTypography.sans(scale(13), weight: .semibold))
                .foregroundStyle(WelcomeLoopPalette.dividerInk)
                .frame(width: scale(30), height: scale(30))
                .background(WelcomeLoopPalette.divider, in: Circle())
                .shadow(color: WelcomeLoopPalette.tagShade, radius: scale(4), y: scale(2))
                .opacity(lineScale)
        }
        .frame(width: scale(30))
    }

    private var labels: some View {
        ZStack {
            label(sample.before).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            label(sample.after).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            Text(sample.illustration)
                .font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
                .foregroundStyle(PhotoOverlayPalette.ink)
                .lineLimit(1)
                .padding(.horizontal, scale(8))
                .padding(.vertical, scale(4))
                .background(WelcomeLoopPalette.tagShade, in: Capsule())
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        }
        .padding(scale(8))
        .opacity(labelsOpacity)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(WelcomeLoopTypography.sans(scale(12), weight: .semibold))
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .padding(.horizontal, scale(9))
            .padding(.vertical, scale(5))
            .background(Palette.surface, in: Capsule())
    }
}
