//
//  BarVeilContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The bar's title over the veil, with the worst that can pass beneath it: black on the light page (a hero card), white
/// on the dark one.
@Suite("Bar veil contrast")
struct BarVeilContrastTests {
    @Test("The title keeps 4.5:1 over anything that scrolls under the bar", arguments: Appearance.all)
    @MainActor
    func titleOverTheVeil(appearance: Appearance) {
        let traits = appearance.traits
        let ground = UIColor(Palette.bg).resolvedColor(with: traits)
        let beneath: CGFloat = appearance.isDark ? 1 : 0
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        ground.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func over(_ channel: CGFloat) -> CGFloat { channel * BarVeil.opacity + beneath * (1 - BarVeil.opacity) }
        let seen = UIColor(red: over(red), green: over(green), blue: over(blue), alpha: 1)
        let ratio = ContrastRatio.between(UIColor(Palette.ink).resolvedColor(with: traits), seen)
        #expect(ratio >= 4.5, "title over the veil is \(ratio):1 in \(appearance.testDescription)")
    }
}
