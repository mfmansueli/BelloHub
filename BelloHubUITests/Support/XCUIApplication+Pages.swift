//
//  XCUIApplication+Pages.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Saves the screen as `<name>.png` and, while it scrolls, each further page as `<name>-p2.png`, `-p3`… until the
    /// page stops changing (at most `maxPages`), then scrolls back up as many pages, so the test goes on where it was.
    /// Review shots have to show what sits below the fold, not only the top of a long screen (owner, 2026-11-30).
    /// Pages are compared on a small thumbnail with a tolerance, so a blinking caret or the clock does not count as a
    /// new page.
    func savePages(_ name: String, in folder: URL, maxPages: Int = 8) {
        var last = screenshot()
        try? last.pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
        var scrolled = 0
        for page in 2...max(2, maxPages) {
            dragScreen(from: 0.78, to: 0.28)
            let shot = screenshot()
            guard Self.differs(shot, last) else { break }
            scrolled += 1
            last = shot
            try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(name)-p\(page).png"))
        }
        for _ in 0..<scrolled { dragScreen(from: 0.28, to: 0.78) }
    }

    private func dragScreen(from start: CGFloat, to end: CGFloat) {
        let from = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start))
        let to = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: end))
        from.press(forDuration: 0.05, thenDragTo: to)
    }

    /// More than 1% of a 90×195 thumbnail's pixels changed.
    private static func differs(_ first: XCUIScreenshot, _ second: XCUIScreenshot) -> Bool {
        let one = thumbnail(first), two = thumbnail(second)
        guard one.count == two.count else { return true }
        var changed = 0
        for pixel in stride(from: 0, to: one.count, by: 4) {
            let delta = (0..<3).map { abs(Int(one[pixel + $0]) - Int(two[pixel + $0])) }.max() ?? 0
            if delta > 24 { changed += 1 }
        }
        return changed * 100 > one.count / 4
    }

    private static func thumbnail(_ shot: XCUIScreenshot) -> [UInt8] {
        let width = 90, height = 195
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        guard let image = shot.image.cgImage else { return bytes }
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }
}
