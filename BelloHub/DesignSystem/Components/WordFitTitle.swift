//
//  WordFitTitle.swift
//  BelloHub
//

import SwiftUI

/// A title she wrote herself ("Acompanhamento da pele"), in the largest size in which its longest word fits the line,
/// so a large text size never breaks a word in the middle: each of `fonts`, the largest first, and then the last one
/// held at a smaller text size. At the normal text sizes it is the first.
struct WordFitTitle: View {
    let text: String
    var fonts = [Typography.title, Typography.subtitle, Typography.emphasis]
    var color = Palette.ink
    var isHeader = true
    var isCentered = false

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Array(fonts.enumerated()), id: \.offset) { _, font in title(font) }
            if let smallest = fonts.last {
                ForEach(Self.smallerSizes(than: typeSize), id: \.self) { size in
                    title(smallest).dynamicTypeSize(size)
                }
            }
        }
        .foregroundStyle(color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .accessibilityAddTraits(isHeader ? .isHeader : [])
    }

    /// Every text size below hers, the largest first.
    static func smallerSizes(than size: DynamicTypeSize) -> [DynamicTypeSize] {
        DynamicTypeSize.allCases.filter { $0 < size }.reversed()
    }

    private func title(_ font: TypographyToken) -> some View {
        WordFitLayout {
            Text(verbatim: text)
                .font(font)
                // For the accessibility audit, which reads this text inside the title's element: it holds a smaller
                // size on purpose so no word breaks. The title's own identifier, set by its screen, stays outside.
                .accessibilityIdentifier("wordFit.title")
                .multilineTextAlignment(isCentered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: isCentered ? .center : .leading)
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
