//
//  WordFitTitle.swift
//  BelloHub
//

import SwiftUI

/// A title she wrote herself ("Acompanhamento da pele"), in the largest size in which its longest word fits the line,
/// so a large text size never breaks a word in the middle: `title`, `subtitle`, the emphasis font, and then the
/// emphasis font held at a smaller text size. At the normal text sizes it is the `title` size.
struct WordFitTitle: View {
    let text: String

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            title(Typography.title)
            title(Typography.subtitle)
            title(Typography.emphasis)
            ForEach(Self.smallerSizes(than: typeSize), id: \.self) { size in
                title(Typography.emphasis).dynamicTypeSize(size)
            }
        }
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .accessibilityAddTraits(.isHeader)
    }

    /// Every text size below hers, the largest first.
    static func smallerSizes(than size: DynamicTypeSize) -> [DynamicTypeSize] {
        DynamicTypeSize.allCases.filter { $0 < size }.reversed()
    }

    private func title(_ font: TypographyToken) -> some View {
        WordFitLayout {
            Text(verbatim: text)
                .font(font)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array(WordFitLayout.words(of: text).enumerated()), id: \.offset) { _, word in
                Text(verbatim: word).font(font).fixedSize().hidden()
            }
        }
    }
}

#if DEBUG
#Preview {
    WordFitTitle(text: "Acompanhamento da pele")
        .padding(Spacing.gutter)
        .background(Palette.bg)
}
#endif
