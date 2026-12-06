//
//  IntelligenceButton.swift
//  BelloHub
//

import SwiftUI

/// The full-width door to "her own form" (D189, plan section F6): an icon tile, the title, and on an iPhone with
/// Apple Intelligence the words "Apple Intelligence" in the hero's colors, a light that turns along the border
/// (`rotatingGradientBorder`) and a shine that crosses it now and then, as on the Pro button (`shineSweep`, composited
/// so the words stay readable under it). On an iPhone without Apple Intelligence it is the same button without the
/// name and without the light. Both lights stand still with Reduce Motion, in Low Power Mode and in UI tests. The name
/// is text only: never Apple's logo or symbol. Generic: the screen gives the words, the icon and the action.
struct IntelligenceButton: View {
    let title: Text
    var icon: Icon = .scan
    var area: IconTile.Area = .forms
    /// The iPhone has Apple Intelligence on: the name and the light show.
    let showsIntelligence: Bool
    var identifier: String?
    let action: () -> Void

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                IconTile(icon: icon, area: area)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if showsIntelligence {
                        // A product name, the same in every language.
                        Text(verbatim: "Apple Intelligence")
                            .font(Typography.footnoteStrong)
                            .foregroundStyle(LinearGradient(
                                colors: IntelligencePalette.colors, startPoint: .leading, endPoint: .trailing
                            ))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Self.minHeight)
            .background(Palette.surface, in: shape)
            .contentShape(shape)
        }
        .buttonStyle(RowPressStyle())
        .rotatingGradientBorder(
            in: shape, colors: IntelligencePalette.colors, glow: IntelligencePalette.glow,
            isActive: showsIntelligence
        )
        .shineSweep(in: shape, isActive: showsIntelligence)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier ?? "")
    }

    /// The height of the two buttons beside which it sits: a 44 pt tile plus its padding.
    static let minHeight: CGFloat = 64
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        IntelligenceButton(title: Text(verbatim: "From your own form"), showsIntelligence: true) {}
        IntelligenceButton(title: Text(verbatim: "From your own form"), showsIntelligence: false) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
