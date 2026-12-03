//
//  BrandOpeningFrameTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The frames of the animated icon as they are drawn (D165): something on the page from the drop on, the icon's own
/// orange in the end, and nothing on the first frame. Set `BELLO_OPENING_FRAMES` to a folder to keep the pictures.
@MainActor
@Suite("BrandOpening frames")
struct BrandOpeningFrameTests {
    private static let times: [TimeInterval] = [0, 0.1, 0.28, 0.5, 0.64, 0.86, 1.1, 1.3, BrandOpeningTimeline.duration]

    private func render(_ time: TimeInterval, scheme: ColorScheme) throws -> UIImage {
        let view = BrandOpening(time: time)
            .frame(width: 393, height: 600)
            .background(Palette.bg)
            .environment(\.colorScheme, scheme)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        return try #require(renderer.uiImage)
    }

    @Test("Each frame draws what its moment says", arguments: [ColorScheme.light, .dark])
    func frames(scheme: ColorScheme) throws {
        for (index, time) in Self.times.enumerated() {
            let image = try render(time, scheme: scheme)
            if let folder = ProcessInfo.processInfo.environment["BELLO_OPENING_FRAMES"] {
                let name = "\(scheme == .dark ? "dark" : "light")-\(index).png"
                try image.pngData()?.write(to: URL(filePath: folder).appending(path: name))
            }
            let drawn = try Self.share(of: image) { pixel, ground in !pixel.isClose(to: ground) }
            if time == 0 {
                #expect(drawn == 0, "something is on the first frame")
            } else {
                #expect(drawn > 0.001, "nothing is drawn at \(time)")
            }
        }
        let last = try render(BrandOpeningTimeline.duration, scheme: scheme)
        let tile = Pixel(red: 0xE8, green: 0x4A, blue: 0x10)
        let orange = try Self.share(of: last) { pixel, _ in pixel.isClose(to: tile) }
        #expect(orange > 0.04, "the icon's orange is not on the last frame")
    }

    // MARK: - Helpers

    private struct Pixel {
        let red: Int
        let green: Int
        let blue: Int

        func isClose(to other: Pixel) -> Bool {
            abs(red - other.red) < 12 && abs(green - other.green) < 12 && abs(blue - other.blue) < 12
        }
    }

    /// How much of the picture answers yes, next to the picture's own corner.
    private static func share(of image: UIImage, where matches: (Pixel, Pixel) -> Bool) throws -> Double {
        let source = try #require(image.cgImage)
        let width = source.width, height = source.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
        func pixel(_ index: Int) -> Pixel {
            Pixel(red: Int(bytes[index * 4]), green: Int(bytes[index * 4 + 1]), blue: Int(bytes[index * 4 + 2]))
        }
        let ground = pixel(0)
        let count = (0..<width * height).count { matches(pixel($0), ground) }
        return Double(count) / Double(width * height)
    }
}
