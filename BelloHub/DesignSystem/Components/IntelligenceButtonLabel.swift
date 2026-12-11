//
//  IntelligenceButtonLabel.swift
//  BelloHub
//

import SwiftUI

/// What `IntelligenceButton` shows inside its menu: the icon tile, the title, and on an iPhone with Apple Intelligence
/// the name after the system's `apple.intelligence` symbol, on the surface. Its own view because a `Menu` is drawn by
/// UIKit, which `ImageRenderer` cannot draw: the component snapshots check this face, with the same border and shine
/// the button puts around it, in every language and size.
struct IntelligenceButtonLabel: View {
    /// The words of the button, already in the screen's language, so their longest word can be measured.
    let title: String
    /// What the door does, one line under the title (F1, #15).
    var detail: String?
    var icon: Icon = .scan
    var area: IconTile.Area = .forms
    /// The iPhone has Apple Intelligence on: the name shows.
    let showsIntelligence: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight
    /// The Apple Intelligence symbol and its gap before the name, growing with the text.
    @ScaledMetric(relativeTo: .footnote) private var symbolWidth: CGFloat = 20

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
    }

    var body: some View {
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
        .frame(maxWidth: .infinity, minHeight: IntelligenceButtonMetrics.minHeight)
        .background(Palette.surface, in: shape)
        .contentShape(shape)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: title)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                Text(verbatim: detail)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showsIntelligence {
                // A product name, the same in every language, after the system's symbol for it. The symbol only
                // repeats the name, so VoiceOver reads the name once.
                Label {
                    Text(verbatim: IntelligenceButtonMetrics.intelligenceName)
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
            of: WordFitLayout.words(of: IntelligenceButtonMetrics.intelligenceName), at: dynamicTypeSize,
            legibilityWeight: legibilityWeight
        )
        return max(titleWidth, name + symbolWidth)
    }
}

#if DEBUG
#Preview {
    IntelligenceButtonLabel(title: "From your own form", showsIntelligence: true)
        .padding()
        .background(Palette.bg)
}
#endif
