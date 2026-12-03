//
//  BrandLockup.swift
//  BelloHub
//

import SwiftUI

/// The mark with the two-line name ("Bello" over "Hub"), in the letters of the animated icon (`BrandNameWord`, D165).
/// The name is the brand's, the same in every language, so it is never localized.
struct BrandLockup: View {
    var markSize: CGFloat = 56

    private var letterSize: CGFloat { markSize * 0.52 }

    var body: some View {
        HStack(spacing: Spacing.row) {
            BrandMark(size: markSize)
            VStack(alignment: .leading, spacing: letterSize * BrandNameWord.gap) {
                ForEach(BrandNameWord.allCases, id: \.self) { word in
                    word.image.resizable()
                        .frame(width: letterSize * word.width, height: letterSize * BrandNameWord.height)
                }
            }
            .foregroundStyle(Palette.ink)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "Bello Hub"))
        // A logo, read as an image: its fixed size is the brand's, not body text that should follow Dynamic Type.
        .accessibilityAddTraits(.isImage)
    }
}
