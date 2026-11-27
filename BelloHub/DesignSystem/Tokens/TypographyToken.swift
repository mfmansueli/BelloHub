//
//  TypographyToken.swift
//  BelloHub
//

import SwiftUI

/// One style of the type scale (`Typography`): family, size, the text style it scales with, and weight. A view
/// applies it with `.font(_:)`, which resolves it against the environment's Bold Text setting. Pure, so the weight
/// mapping and the resolved fonts are tested without a view.
struct TypographyToken: Equatable, Sendable {
    enum Family: Equatable, Sendable {
        /// Fraunces: headings, hero times, numerals.
        case serif
        /// DM Sans: the interface.
        case sans
    }

    let family: Family
    let size: CGFloat
    let textStyle: Font.TextStyle
    let weight: Font.Weight
    var monospacedDigits = false

    /// The font for this style. With Bold Text on (`legibilityWeight == .bold`) the weight steps up one notch, as the
    /// system fonts do: DM Sans regular becomes semibold, semibold becomes bold, Fraunces medium becomes semibold.
    /// Both bundled fonts are variable, so every weight exists (`FontRegistryTests`).
    func font(legibilityWeight: LegibilityWeight? = nil) -> Font {
        let name = family == .serif ? FontRegistry.serifFamily : FontRegistry.sansFamily
        let resolved = legibilityWeight == .bold ? Self.boldTextWeight(for: weight) : weight
        let font = Font.custom(name, size: size, relativeTo: textStyle).weight(resolved)
        return monospacedDigits ? font.monospacedDigit() : font
    }

    /// The same style in another weight (a heavier label in one row).
    func weight(_ weight: Font.Weight) -> TypographyToken {
        TypographyToken(
            family: family, size: size, textStyle: textStyle, weight: weight, monospacedDigits: monospacedDigits
        )
    }

    /// The same style with digits of equal width, for codes and counters that change in place.
    func monospacedDigit() -> TypographyToken {
        TypographyToken(family: family, size: size, textStyle: textStyle, weight: weight, monospacedDigits: true)
    }

    /// The weight Bold Text asks for: one step heavier, the way the system bolds San Francisco. Regular goes to
    /// semibold rather than medium because medium is too close to regular in DM Sans to be noticed.
    static func boldTextWeight(for weight: Font.Weight) -> Font.Weight {
        let ladder: [(Font.Weight, Font.Weight)] = [
            (.ultraLight, .light), (.thin, .regular), (.light, .medium), (.regular, .semibold), (.medium, .semibold),
            (.semibold, .bold), (.bold, .heavy), (.heavy, .black)
        ]
        return ladder.first { $0.0 == weight }?.1 ?? .black
    }
}
