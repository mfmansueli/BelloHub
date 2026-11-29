//
//  SnapshotConfiguration.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI

/// One cell of the snapshot sweep (`ComponentSnapshot`): a localization, a theme, a text size and an iPhone width. The
/// component is drawn at the screen's width minus its host's gutters, as on the device.
struct SnapshotConfiguration: Hashable, Sendable, CustomStringConvertible {
    enum Theme: String, CaseIterable, Sendable {
        case light
        case dark
        /// Light with Increase Contrast: the `lightIncreased` tokens (`Color(light:dark:lightIncreased:)`).
        case contrast
    }

    let localization: AppLocalization
    let theme: Theme
    let typeSize: DynamicTypeSize
    /// The iPhone's width in points: 375 (SE), 402 (17), 440 (17 Pro Max).
    let screenWidth: CGFloat

    var description: String {
        "\(localization.rawValue) · \(Self.name(of: typeSize)) · \(Int(screenWidth)) · \(theme.rawValue)"
    }

    /// A file name for the cell: `de-accessibility3-375-dark`.
    var fileStem: String {
        "\(localization.rawValue)-\(Self.name(of: typeSize))-\(Int(screenWidth))-\(theme.rawValue)"
    }

    var locale: Locale { localization.locale }

    var layoutDirection: LayoutDirection { localization.isRightToLeft ? .rightToLeft : .leftToRight }

    var colorScheme: ColorScheme { theme == .dark ? .dark : .light }

    var contrast: ColorSchemeContrast { theme == .contrast ? .increased : .standard }

    /// The text size as Settings names it; `large` is the default.
    static func name(of size: DynamicTypeSize) -> String {
        switch size {
        case .large: "default"
        case .xxxLarge: "xxxLarge"
        case .accessibility1: "accessibility1"
        case .accessibility2: "accessibility2"
        case .accessibility3: "accessibility3"
        case .accessibility4: "accessibility4"
        case .accessibility5: "accessibility5"
        default: String(describing: size)
        }
    }
}
