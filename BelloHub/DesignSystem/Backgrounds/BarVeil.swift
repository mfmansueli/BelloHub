//
//  BarVeil.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The veil under every navigation bar (owner, 2026-12-03, D152): nothing while the page is at its top, and the page's
/// own ground, fading out under the title, once content goes beneath it. With the soft scroll edge there is no box and
/// no line, and the title stays readable over the dark hero cards, where the soft edge alone left black words on grey.
///
/// Set once, through the bar's appearance: SwiftUI's `toolbarBackground` would have to be repeated on every screen.
enum BarVeil {
    /// How much of the page's ground is behind the words of the bar (measured by `BarVeilContrastTests`).
    static let opacity: CGFloat = 0.92
    /// Where the fade starts, from the bar's top (status bar included): under the title's last line.
    static let fadeStart: CGFloat = 0.84

    @MainActor
    static func install() {
        let scrolled = UINavigationBarAppearance()
        scrolled.configureWithTransparentBackground()
        scrolled.backgroundImage = image
        scrolled.backgroundImageContentMode = .scaleToFill
        let bar = UINavigationBar.appearance()
        bar.standardAppearance = scrolled
        bar.compactAppearance = scrolled
        let atTop = UINavigationBarAppearance()
        atTop.configureWithTransparentBackground()
        bar.scrollEdgeAppearance = atTop
        bar.compactScrollEdgeAppearance = atTop
    }

    /// One picture for light and one for dark, so the bar follows the appearance by itself.
    private static var image: UIImage {
        let asset = UIImageAsset()
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            asset.register(drawn(UIColor(Palette.bg).resolvedColor(with: traits)), with: traits)
        }
        return asset.image(with: UITraitCollection(userInterfaceStyle: .light))
    }

    private static func drawn(_ ground: UIColor) -> UIImage {
        let size = CGSize(width: 1, height: 120)
        return UIGraphicsImageRenderer(size: size).image { context in
            let colors = [
                ground.withAlphaComponent(opacity).cgColor, ground.withAlphaComponent(opacity).cgColor,
                ground.withAlphaComponent(0).cgColor
            ]
            guard let gradient = CGGradient(
                colorsSpace: nil, colors: colors as CFArray, locations: [0, fadeStart, 1]
            ) else { return }
            context.cgContext.drawLinearGradient(
                gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: []
            )
        }
    }
}
