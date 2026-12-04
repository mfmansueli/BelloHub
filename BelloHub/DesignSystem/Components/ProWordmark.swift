//
//  ProWordmark.swift
//  BelloHub
//

import SwiftUI

/// "Bello Hub PRO": the plan's name as a wordmark (D178), "PRO" spaced out in metal with a moving light
/// (`MetallicShine`). The brand's name is never translated. Read as one element, "Bello Hub Pro".
struct ProWordmark: View {
    var font = Typography.metaStrong
    /// The color of "Bello Hub".
    var ink = Palette.ink

    /// The space between the letters of "PRO", in ems.
    private static let proTracking: CGFloat = 0.14

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text(verbatim: "Bello Hub").font(font).foregroundStyle(ink)
            Text(verbatim: "PRO")
                .tracking(font.size * Self.proTracking)
                .font(font.weight(.heavy))
                .metallicShine()
        }
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: PlanProducts.groupName))
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ProWordmark()
        ProWordmark(font: Typography.emphasis)
    }
    .padding()
    .background(Palette.bg)
}
