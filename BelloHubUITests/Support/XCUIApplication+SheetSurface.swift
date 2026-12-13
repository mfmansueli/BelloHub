//
//  XCUIApplication+SheetSurface.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// `Palette.bg`, the one background of every screen and sheet, in each theme.
    static let screenBackground = [
        "dark": ScreenPixels.RGB(hex: 0x0E0E0E), "light": ScreenPixels.RGB(hex: 0xF4F4F3)
    ]

    /// The edges ("leading", "trailing") where a strip of another color than `Palette.bg` runs down most of the
    /// screen's body, from below the navigation bar (or `top`) to above the bottom bars: the sheet's grey beside a
    /// narrower column (SHEET-1, the owner's case: about 30 pt of one flat grey down the whole body). A row counts
    /// when the edge is not `Palette.bg` and stays one flat color over 9 pt inward; a card's shadow reaching the edge
    /// in light fades across that width, so it does not count. The strip is also one color from top to bottom: the
    /// mist's clouds (`screenMist`, `onClientMist`) are flat across 9 pt too, but they drift from purple to teal down
    /// the edge, and in dark they read as a trailing strip on the service, add-on, export and new-service sheets
    /// (W8 audit: 53-58% of rows, under 2% of them near one color). `inset` moves the columns in from the screen's
    /// edges: a sheet at a partial height floats a little inside them.
    @MainActor
    func stripSides(in shot: XCUIScreenshot, theme: String, from top: CGFloat = 150, inset: CGFloat = 1) -> [String] {
        let screen = windows.firstMatch.frame
        guard let pixels = ScreenPixels(shot, screenWidth: screen.width),
              let background = Self.screenBackground[theme] else { return ["unreadable"] }
        let rows = Array(stride(from: top, to: screen.height - 140, by: 4))
        func hasStrip(edge: CGFloat, inward: CGFloat) -> Bool {
            let strip: [ScreenPixels.RGB] = rows.compactMap { row in
                guard let outer = pixels.color(at: CGPoint(x: edge, y: row)),
                      let inner = pixels.color(at: CGPoint(x: inward, y: row)),
                      outer.distance(to: background) >= 10, outer.distance(to: inner) < 4 else { return nil }
                return outer
            }
            guard !rows.isEmpty, Double(strip.count) / Double(rows.count) >= 0.5 else { return false }
            let color = Self.median(of: strip)
            let flat = strip.filter { $0.distance(to: color) < 6 }
            return Double(flat.count) / Double(rows.count) >= 0.5
        }
        var sides: [String] = []
        if hasStrip(edge: inset, inward: inset + 9) { sides.append("leading") }
        if hasStrip(edge: screen.width - inset - 1, inward: screen.width - inset - 10) { sides.append("trailing") }
        return sides
    }

    /// The color in the middle of each channel: the strip's own color, whatever crosses it here and there.
    private static func median(of colors: [ScreenPixels.RGB]) -> ScreenPixels.RGB {
        func middle(_ channel: (ScreenPixels.RGB) -> Int) -> Int {
            let sorted = colors.map(channel).sorted()
            return sorted.isEmpty ? 0 : sorted[sorted.count / 2]
        }
        return ScreenPixels.RGB(red: middle(\.red), green: middle(\.green), blue: middle(\.blue))
    }

    /// Whether the tallest scroll view on screen is narrower than the screen: its content did not take the width, so
    /// the screen's text sits off the gutter in a column (the import result, SHEET-1).
    @MainActor
    var mainScrollViewIsNarrow: Bool {
        let screen = windows.firstMatch.frame
        let tallest = scrollViews.allElementsBoundByIndex.map(\.frame).filter { $0.height > screen.height / 3 }
            .max { $0.height < $1.height }
        guard let tallest else { return false }
        return tallest.width < screen.width - 2
    }
}
