//
//  ShineContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The purchase button's label under the brightest point of its shine (`ShineSweep`): the band is rendered over the
/// button's fill and over its label color as the app composites it (the overlay blend, at its peak opacity), and the
/// two results are measured against each other in every appearance.
@Suite("Shine contrast")
struct ShineContrastTests {
    private static let size = CGSize(width: 200, height: 54)

    @Test("The primary label keeps 4.5:1 at the band's brightest point", arguments: Appearance.all)
    @MainActor
    func labelUnderTheShine(appearance: Appearance) throws {
        let traits = appearance.traits
        let fill = try Self.renderedPeak(Palette.action, traits: traits)
        let label = try Self.renderedPeak(Palette.onAction, traits: traits)
        let plainFill = UIColor(Palette.action).resolvedColor(with: traits)
        #expect(Self.luminance(fill) > Self.luminance(plainFill), "the sample must hold the band's light")
        let ratio = ContrastRatio.between(label, fill)
        #expect(ratio >= 4.5, "label under the shine is \(ratio):1 in \(appearance.testDescription)")
    }

    /// The color at the middle of a 200 x 54 swatch of `color` with the band halfway across it, where it is brightest.
    @MainActor
    private static func renderedPeak(_ color: Color, traits: UITraitCollection) throws -> UIColor {
        let swatch = Color(uiColor: UIColor(color).resolvedColor(with: traits))
            .frame(width: size.width, height: size.height)
            .overlay { ShineBand(progress: 0.5).blendMode(.overlay) }
        let renderer = ImageRenderer(content: swatch)
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        var pixel = [UInt8](repeating: 0, count: 4)
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        try pixel.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            // The swatch's middle pixel lands on the context's only pixel.
            context.draw(image, in: CGRect(
                x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height
            ))
        }
        return UIColor(
            red: CGFloat(pixel[0]) / 255, green: CGFloat(pixel[1]) / 255, blue: CGFloat(pixel[2]) / 255, alpha: 1
        )
    }

    private static func luminance(_ color: UIColor) -> Double {
        ContrastRatio.between(color, .black) * 0.05 - 0.05
    }
}
