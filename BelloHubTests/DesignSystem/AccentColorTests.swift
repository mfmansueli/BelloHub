//
//  AccentColorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The tint iOS uses where no screen sets one is the app's ink, never the system blue (AD-14, AD-48, FC-25: an empty
/// `AccentColor` and no `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME` left controls and text carets blue).
@MainActor
@Suite("Accent color")
struct AccentColorTests {
    private func components(_ color: UIColor, _ appearance: Appearance) -> [Int] {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.resolvedColor(with: appearance.traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue, alpha].map { Int(($0 * 255).rounded()) }
    }

    @Test("The asset catalog's accent is the selection ink in every appearance", arguments: Appearance.all)
    func asset(appearance: Appearance) throws {
        let accent = try #require(UIColor(named: "AccentColor"))
        #expect(components(accent, appearance) == components(UIColor(Palette.selectionInk), appearance))
    }

    @Test("A window with no tint of its own gets the accent, not the system blue", arguments: Appearance.all)
    func windowTint(appearance: Appearance) {
        let tint = UIWindow(frame: .zero).tintColor ?? .clear
        #expect(components(tint, appearance) == components(UIColor(Palette.selectionInk), appearance))
        #expect(components(tint, appearance) != components(.systemBlue, appearance))
    }
}
