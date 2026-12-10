//
//  IntelligenceContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The Apple Intelligence door (`IntelligenceButton`): its turning border and the words "Apple Intelligence" are
/// measured at their weakest point, not at the four stops only: every blend between two neighbouring colors on the
/// ring, against the button's surface, in every appearance. The title is measured under the shine at its brightest.
@Suite("Intelligence contrast")
struct IntelligenceContrastTests {
    /// Points sampled between two neighbouring colors of the ring.
    private static let steps = 16

    @MainActor
    private static func ring(_ traits: UITraitCollection) -> [UIColor] {
        let stops = IntelligencePalette.colors.map { UIColor($0).resolvedColor(with: traits) }
        return stops.indices.flatMap { index in
            let from = stops[index]
            let to = stops[(index + 1) % stops.count]
            return (0..<steps).map { blend(from, to, CGFloat($0) / CGFloat(steps)) }
        }
    }

    private static func blend(_ from: UIColor, _ to: UIColor, _ amount: CGFloat) -> UIColor {
        let start = components(from)
        let end = components(to)
        let mixed = zip(start, end).map { $0 + ($1 - $0) * amount }
        return UIColor(red: mixed[0], green: mixed[1], blue: mixed[2], alpha: 1)
    }

    private static func components(_ color: UIColor) -> [CGFloat] {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue]
    }

    @Test("The turning border reads 3:1 on the surface at its weakest point", arguments: Appearance.all)
    @MainActor
    func border(appearance: Appearance) {
        let surface = UIColor(Palette.surface).resolvedColor(with: appearance.traits)
        let weakest = Self.ring(appearance.traits).map { ContrastRatio.between($0, surface) }.min() ?? 0
        #expect(weakest >= 3, "border at \(weakest):1 in \(appearance.testDescription)")
    }

    @Test("\"Apple Intelligence\" reads 4.5:1 on the surface at every point of its gradient", arguments: Appearance.all)
    @MainActor
    func label(appearance: Appearance) {
        let surface = UIColor(Palette.surface).resolvedColor(with: appearance.traits)
        let stops = IntelligencePalette.colors.map { UIColor($0).resolvedColor(with: appearance.traits) }
        let along = stops.indices.dropLast().flatMap { index in
            (0...Self.steps).map { Self.blend(stops[index], stops[index + 1], CGFloat($0) / CGFloat(Self.steps)) }
        }
        let weakest = along.map { ContrastRatio.between($0, surface) }.min() ?? 0
        #expect(weakest >= 4.5, "label at \(weakest):1 in \(appearance.testDescription)")
    }

    @Test("The title keeps 4.5:1 under the shine at its brightest", arguments: Appearance.all)
    @MainActor
    func titleUnderTheShine(appearance: Appearance) throws {
        let traits = appearance.traits
        let surface = try Self.renderedPeak(Palette.surface, traits: traits)
        let ink = try Self.renderedPeak(Palette.ink, traits: traits)
        let ratio = ContrastRatio.between(ink, surface)
        #expect(ratio >= 4.5, "title under the shine at \(ratio):1 in \(appearance.testDescription)")
    }

    /// The middle of a swatch of `color` with the shine's band halfway across it, composited as the button does.
    @MainActor
    private static func renderedPeak(_ color: Color, traits: UITraitCollection) throws -> UIColor {
        let size = CGSize(width: 200, height: IntelligenceButtonMetrics.minHeight)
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
            context.draw(image, in: CGRect(
                x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height
            ))
        }
        return UIColor(
            red: CGFloat(pixel[0]) / 255, green: CGFloat(pixel[1]) / 255, blue: CGFloat(pixel[2]) / 255, alpha: 1
        )
    }
}
