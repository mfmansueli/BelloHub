//
//  IconMetrics.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// How big an icon is at a text size (accessibility-parity.md item 5): it grows with Dynamic Type like the text next to
/// it, following the text style closest to its own size, up to the AX3 size. Above AX3 the text keeps growing and the
/// icon stops (about 2.3 times its default), so a glyph in a 44 pt button or a badge disc never outgrows it and a row
/// keeps room for the words, which carry the meaning. Pure, so the curve is tested without a view.
enum IconMetrics {
    /// The largest text size icons follow.
    static let largestSize = DynamicTypeSize.accessibility3

    /// `size` points at the default size (Large), scaled for `dynamicTypeSize`.
    static func scaled(_ size: CGFloat, for dynamicTypeSize: DynamicTypeSize) -> CGFloat {
        let category = UIContentSizeCategory(min(dynamicTypeSize, largestSize))
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        return UIFontMetrics(forTextStyle: textStyle(for: size)).scaledValue(for: size, compatibleWith: traits)
    }

    /// The text style whose default size is closest to `size`, so a 13 pt chevron scales like footnote text and a
    /// 28 pt symbol like a title.
    static func textStyle(for size: CGFloat) -> UIFont.TextStyle {
        switch size {
        case ..<12: .caption2
        case ..<13: .caption1
        case ..<14: .footnote
        case ..<16: .subheadline
        case ..<17: .callout
        case ..<20: .body
        case ..<22: .title3
        case ..<28: .title2
        case ..<34: .title1
        default: .largeTitle
        }
    }
}
