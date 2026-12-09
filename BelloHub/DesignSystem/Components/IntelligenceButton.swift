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
/// shows with the system's own `apple.intelligence` symbol in the same colors (forms plan decision 7, D218), only where
/// the iPhone has Apple Intelligence; never Apple's logo. Generic: the screen gives the words, the icon and the action.
struct IntelligenceButton: View {
    /// The words of the button, already in the screen's language, so their longest word can be measured.
    let title: String
    var icon: Icon = .scan
    var area: IconTile.Area = .forms
    /// The iPhone has Apple Intelligence on: the name and the light show.
    let showsIntelligence: Bool
    var identifier: String?
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight
    /// The Apple Intelligence symbol and its gap before the name, growing with the text.
    @ScaledMetric(relativeTo: .footnote) private var symbolWidth: CGFloat = 20

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            // The tile beside the words while their longest word fits whole there; above them when it would not
            // (Turkish "formunuzdan" broke as "formunuzda|n" at a large text size, FormDoors snapshots).
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.sm) {
                    IconTile(icon: icon, area: area)
                    words.frame(idealWidth: widestWord, maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    IconTile(icon: icon, area: area)
                    words.frame(maxWidth: .infinity, alignment: .leading)
                }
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

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: title)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if showsIntelligence {
                // A product name, the same in every language, after the system's symbol for it. The symbol only
                // repeats the name, so VoiceOver reads the name once.
                Label {
                    Text(verbatim: Self.intelligenceName)
                } icon: {
                    Image(icon: .appleIntelligence)
                        .accessibilityHidden(true)
                }
                .labelStyle(.titleAndIcon)
                .font(Typography.footnoteStrong)
                .foregroundStyle(LinearGradient(
                    colors: IntelligencePalette.colors, startPoint: .leading, endPoint: .trailing
                ))
                .accessibilityIdentifier("intelligence.symbol")
            }
        }
    }

    /// The width the words need so none breaks: the title's longest word, or the product name's.
    private var widestWord: CGFloat {
        let titleWidth = Typography.bodyStrong.widestWord(
            of: WordFitLayout.words(of: title), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
        guard showsIntelligence else { return titleWidth }
        let name = Typography.footnoteStrong.widestWord(
            of: WordFitLayout.words(of: Self.intelligenceName), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
        return max(titleWidth, name + symbolWidth)
    }

    private static let intelligenceName = "Apple Intelligence"

    /// The height of the two buttons beside which it sits: a 44 pt tile plus its padding.
    static let minHeight: CGFloat = 64
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        IntelligenceButton(title: "From your own form", showsIntelligence: true) {}
        IntelligenceButton(title: "From your own form", showsIntelligence: false) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
