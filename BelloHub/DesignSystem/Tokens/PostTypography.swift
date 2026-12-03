//
//  PostTypography.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The type of the picture she publishes, in pixels of its 1080 px canvas. It never follows Dynamic Type or Bold Text:
/// the post must be the same picture whatever her iPhone's settings are. Fraunces and DM Sans are bundled, so it is
/// also the same on every iPhone.
enum PostTypography {
    /// Largest first; a name takes the first size it fits whole at.
    static let titleSizes: [CGFloat] = [82, 76, 70, 64, 58, 52, 46, 40, 34, 28, 24]
    static let footerSizes: [CGFloat] = [35, 32, 29, 26, 23, 20]
    static let subtitleSize: CGFloat = 38
    static let labelSize: CGFloat = 31
    /// The day under the word: smaller than it, and still about 10 pt where an iPhone shows the post full width.
    static let dateSize: CGFloat = 27
    static let labelTracking: CGFloat = 2.4
    static let pillSize: CGFloat = 36

    static func title(_ size: CGFloat) -> Font {
        .custom(FontRegistry.serifFamily, fixedSize: size).weight(.semibold)
    }

    static func text(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .custom(FontRegistry.sansFamily, fixedSize: size).weight(weight)
    }

    // MARK: Measuring

    static func measuredTitle(_ size: CGFloat) -> UIFont { font(FontRegistry.serifFamily, size: size) }

    static func measuredText(_ size: CGFloat) -> UIFont { font(FontRegistry.sansFamily, size: size) }

    private static func font(_ family: String, size: CGFloat) -> UIFont {
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: family, .traits: [UIFontDescriptor.TraitKey.weight: UIFont.Weight.semibold]
        ])
        return UIFont(descriptor: descriptor, size: size)
    }
}
