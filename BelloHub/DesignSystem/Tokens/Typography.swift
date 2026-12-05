//
//  Typography.swift
//  BelloHub
//

import SwiftUI

/// One scale, nothing outside it (docs/08-DESIGN-SYSTEM.md section 3). Everything goes through
/// `Font.custom(_:size:relativeTo:)`, so Dynamic Type scales it. Each style is a `TypographyToken`, which a view
/// applies with `.font(_:)` (`View+Typography.swift`): the token reads Bold Text from the environment and steps
/// its weight up, because the system only does that for its own fonts (D34). Fraunces (500) carries headlines and
/// big numerals; DM Sans (400 and 600) carries the interface. No light weights, nothing under 11 pt,
/// no all-caps eyebrows.
///
/// Fraunces and DM Sans have no Arabic or Devanagari glyphs: iOS falls back per glyph to the system
/// fonts, which are taller, so `lineSpacing(forSize:language:)` adds the 1.15 multiplier for `ar` and `hi`.
enum Typography {
    // MARK: Fraunces (headings, hero times, numerals)

    /// Her initials on a cover with no photo.
    static let monogram = serif(64, relativeTo: .largeTitle)
    static let moment = serif(40, relativeTo: .largeTitle)
    static let screenTitle = serif(34, relativeTo: .largeTitle)
    static let title = serif(28, relativeTo: .title)
    static let subtitle = serif(24, relativeTo: .title2)
    static let numeral = serif(24, relativeTo: .title2)
    /// A person's name in a navigation bar, once her cover has left the screen.
    static let barName = serif(20, relativeTo: .headline)
    /// The big numeral of an insight tile.
    static let tileNumeral = serif(30, relativeTo: .title)

    // MARK: DM Sans (interface)

    /// A section's title: only `SectionHeader` uses it (D139a; `check-ui-patterns.py` rule 11).
    static let section = sans(18, relativeTo: .title3, weight: .semibold)
    /// The one line of a card or a sheet that stands out at the section's size without being a header: a price in a
    /// plan tile, the highlighted visit's service, a read-only name at the top of a sheet (D139a).
    static let emphasis = sans(20, relativeTo: .title3, weight: .semibold)
    static let body = sans(17, relativeTo: .body)
    static let bodyStrong = sans(17, relativeTo: .body, weight: .semibold)
    static let callout = sans(16, relativeTo: .callout)
    static let calloutStrong = sans(16, relativeTo: .callout, weight: .semibold)
    static let meta = sans(15, relativeTo: .subheadline)
    static let metaStrong = sans(15, relativeTo: .subheadline, weight: .semibold)
    static let footnote = sans(13, relativeTo: .footnote)
    static let footnoteStrong = sans(13, relativeTo: .footnote, weight: .semibold)
    static let caption = sans(12, relativeTo: .caption, weight: .semibold)
    /// The system tab bar draws its own label; this is for custom uses of the same size.
    static let tabLabel = sans(11, relativeTo: .caption2, weight: .semibold)

    /// Tracking for Fraunces at display sizes, as a fraction of the font size (-0.015 em).
    static let displayTracking: CGFloat = -0.015

    // MARK: System controls (measuring only)

    /// The words of the system segmented control as iOS 26 draws them: San Francisco 13 pt, medium in the chosen
    /// segment and regular (narrower) in the others, at every text size, because the control does not follow Dynamic
    /// Type (measured against `UISegmentedControl` in `SegmentedChoiceRowTests`). Only `SegmentFitLayout` uses it,
    /// to measure whether a word fits its segment; it never draws text, so it stays outside the type scale.
    static let systemSegmentLabel = Font.system(size: 13, weight: .medium)
    /// The same words drawn by `SegmentGrid`, the segments' second form, so both forms read alike (D139c): San
    /// Francisco 13 pt at the default size, regular and medium when chosen, following Dynamic Type up to the size the
    /// row allows (the system font, so Bold Text bolds it by itself).
    static let segmentLabel = Font.system(.footnote)
    static let segmentLabelChosen = Font.system(.footnote, weight: .medium)

    // MARK: Scripts without bundled glyphs

    /// Languages whose system fallback fonts need more line height than the Latin fonts.
    static let tallScriptLanguages: Set<String> = ["ar", "hi"]
    static let tallScriptMultiplier: CGFloat = 1.15

    /// Line height multiplier for a language. Pure, so it is tested without a view.
    static func lineHeightMultiplier(for language: Locale.Language = Locale.current.language) -> CGFloat {
        guard let code = language.languageCode?.identifier else { return 1 }
        return tallScriptLanguages.contains(code) ? tallScriptMultiplier : 1
    }

    /// Extra points between lines for text of `size`, to add through `.lineSpacing(_:)`.
    /// A natural line is about 1.2 times the size, which is what the multiplier scales.
    static func lineSpacing(forSize size: CGFloat, language: Locale.Language = Locale.current.language) -> CGFloat {
        (lineHeightMultiplier(for: language) - 1) * size * 1.2
    }

    // MARK: Builders

    private static func serif(_ size: CGFloat, relativeTo style: Font.TextStyle) -> TypographyToken {
        TypographyToken(family: .serif, size: size, textStyle: style, weight: .medium)
    }

    private static func sans(
        _ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .regular
    ) -> TypographyToken {
        TypographyToken(family: .sans, size: size, textStyle: style, weight: weight)
    }
}
