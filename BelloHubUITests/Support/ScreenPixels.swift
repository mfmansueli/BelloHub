//
//  ScreenPixels.swift
//  BelloHubUITests
//

import UIKit
import XCTest

/// The pixels of a screenshot in sRGB, read at points of the screen, so a test can tell what color something is drawn
/// in: XCUITest reports frames and labels, never colors. The screenshot is redrawn into sRGB first, because the
/// simulator captures in the display's color space and the app's tokens (`Color(light:dark:)` hex values) are sRGB.
struct ScreenPixels {
    /// One color, each channel 0...255 in sRGB.
    struct RGB: CustomStringConvertible {
        let red: Int
        let green: Int
        let blue: Int

        init(red: Int, green: Int, blue: Int) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        init(hex: Int) {
            self.init(red: (hex >> 16) & 0xFF, green: (hex >> 8) & 0xFF, blue: hex & 0xFF)
        }

        var description: String { String(format: "#%02X%02X%02X", red, green, blue) }

        /// Perceived brightness, 0...255.
        var luminance: Double { 0.2126 * Double(red) + 0.7152 * Double(green) + 0.0722 * Double(blue) }

        /// Near white: every channel high.
        var isNearWhite: Bool { min(red, green, blue) > 215 }

        /// Euclidean distance in sRGB, 0...441.
        func distance(to other: RGB) -> Double {
            let red = Double(self.red - other.red)
            let green = Double(self.green - other.green)
            let blue = Double(self.blue - other.blue)
            return (red * red + green * green + blue * blue).squareRoot()
        }
    }

    let width: Int
    let height: Int
    /// Pixels per point.
    let scale: CGFloat
    private let bytes: [UInt8]

    /// `screenWidth` is the screen's width in points (`app.windows.firstMatch.frame.width`): it gives the scale.
    @MainActor
    init?(_ screenshot: XCUIScreenshot, screenWidth: CGFloat) {
        guard let image = screenshot.image.cgImage, screenWidth > 0,
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let width = image.width
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        self.width = width
        self.height = height
        self.bytes = bytes
        scale = CGFloat(width) / screenWidth
    }

    /// The color at a point of the screen, in points; nil outside the screenshot.
    func color(at point: CGPoint) -> RGB? {
        let column = Int((point.x * scale).rounded(.down))
        let row = Int((point.y * scale).rounded(.down))
        guard column >= 0, row >= 0, column < width, row < height else { return nil }
        return pixel(column, row)
    }

    /// The share of the pixels inside `rect` (points) for which `test` holds, looking at every `step`-th pixel of
    /// each row and column; 0 when the rect is off the screenshot.
    func share(in rect: CGRect, step: Int = 1, where test: (RGB) -> Bool) -> Double {
        var matching = 0
        var total = 0
        forEachPixel(in: rect, step: step) { color in
            total += 1
            if test(color) { matching += 1 }
        }
        return total == 0 ? 0 : Double(matching) / Double(total)
    }

    /// The mean color inside `rect` (points); nil when the rect is off the screenshot.
    func mean(in rect: CGRect, step: Int = 1) -> RGB? {
        var sums = (red: 0, green: 0, blue: 0)
        var total = 0
        forEachPixel(in: rect, step: step) { color in
            sums.red += color.red
            sums.green += color.green
            sums.blue += color.blue
            total += 1
        }
        guard total > 0 else { return nil }
        return RGB(red: sums.red / total, green: sums.green / total, blue: sums.blue / total)
    }

    // MARK: - Private

    private func pixel(_ column: Int, _ row: Int) -> RGB {
        let index = (row * width + column) * 4
        return RGB(red: Int(bytes[index]), green: Int(bytes[index + 1]), blue: Int(bytes[index + 2]))
    }

    private func forEachPixel(in rect: CGRect, step: Int, _ body: (RGB) -> Void) {
        let minColumn = max(0, Int(rect.minX * scale))
        let maxColumn = min(width, Int(rect.maxX * scale))
        let minRow = max(0, Int(rect.minY * scale))
        let maxRow = min(height, Int(rect.maxY * scale))
        guard minColumn < maxColumn, minRow < maxRow else { return }
        let stride = max(1, step)
        for row in Swift.stride(from: minRow, to: maxRow, by: stride) {
            for column in Swift.stride(from: minColumn, to: maxColumn, by: stride) {
                body(pixel(column, row))
            }
        }
    }
}
