//
//  WordFitTitle.swift
//  BelloHub
//

import SwiftUI

/// A title she wrote herself ("Acompanhamento da pele"), in the largest of three sizes in which its longest word fits
/// the line, so a large text size never breaks a word in the middle. At the normal sizes it is the `title` size.
struct WordFitTitle: View {
    let text: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            title(Typography.title)
            title(Typography.subtitle)
            title(Typography.emphasis)
        }
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .accessibilityAddTraits(.isHeader)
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
