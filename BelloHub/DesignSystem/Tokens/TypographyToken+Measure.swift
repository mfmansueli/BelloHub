//
//  TypographyToken+Measure.swift
//  BelloHub
//

import SwiftUI
import UIKit

extension TypographyToken {
    /// The width of the widest word of `words` in this style at a text size, measured without a view: a hidden copy of
    /// each word would be read as text drawn under the title. Rounded up, so a word of 60.2 pt never gets 60.
    func widestWord(
        of words: [String], at dynamicTypeSize: DynamicTypeSize, legibilityWeight: LegibilityWeight? = nil
    ) -> CGFloat {
        let font = uiFont(at: dynamicTypeSize, legibilityWeight: legibilityWeight)
        return words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max()?.rounded(.up) ?? 0
    }

    /// The style as a UIKit font, for measuring and for a UIKit text view (`EditedTextInput`).
    func uiFont(at dynamicTypeSize: DynamicTypeSize, legibilityWeight: LegibilityWeight?) -> UIFont {
        let resolved = legibilityWeight == .bold ? Self.boldTextWeight(for: weight) : weight
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: family == .serif ? FontRegistry.serifFamily : FontRegistry.sansFamily,
            .traits: [UIFontDescriptor.TraitKey.weight: Self.measuredWeight(resolved)]
        ])
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
        return UIFontMetrics(forTextStyle: measuredTextStyle)
            .scaledFont(for: UIFont(descriptor: descriptor, size: size), compatibleWith: traits)
    }

    private var measuredTextStyle: UIFont.TextStyle {
        switch textStyle {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }

    private static func measuredWeight(_ weight: Font.Weight) -> UIFont.Weight {
        let pairs: [(Font.Weight, UIFont.Weight)] = [
            (.ultraLight, .ultraLight), (.thin, .thin), (.light, .light), (.medium, .medium), (.semibold, .semibold),
            (.bold, .bold), (.heavy, .heavy), (.black, .black)
        ]
        return pairs.first { $0.0 == weight }?.1 ?? .regular
    }
}
