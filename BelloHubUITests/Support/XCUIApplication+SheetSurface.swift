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
    /// screen's body, from below the navigation bar (or `top`) to above the bottom bars: the sheet's grey beside a narrower
    /// column (SHEET-1, the owner's case: about 30 pt of one flat grey down the whole body). A row counts when the
    /// edge is not `Palette.bg` and stays one flat color over 9 pt inward; a card's shadow reaching the edge in light
    /// fades across that width, so it does not count. `inset` moves the columns in from the screen's edges: a sheet
    /// at a partial height floats a little inside them.
    @MainActor
    func stripSides(in shot: XCUIScreenshot, theme: String, from top: CGFloat = 150, inset: CGFloat = 1) -> [String] {
        let screen = windows.firstMatch.frame
        guard let pixels = ScreenPixels(shot, screenWidth: screen.width),
              let background = Self.screenBackground[theme] else { return ["unreadable"] }
        let rows = Array(stride(from: top, to: screen.height - 140, by: 4))
        func hasStrip(edge: CGFloat, inward: CGFloat) -> Bool {
            let stripRows = rows.filter { row in
                guard let outer = pixels.color(at: CGPoint(x: edge, y: row)),
                      let inner = pixels.color(at: CGPoint(x: inward, y: row)) else { return false }
                return outer.distance(to: background) >= 10 && outer.distance(to: inner) < 4
            }
            return !rows.isEmpty && Double(stripRows.count) / Double(rows.count) >= 0.5
        }
        var sides: [String] = []
        if hasStrip(edge: inset, inward: inset + 9) { sides.append("leading") }
        if hasStrip(edge: screen.width - inset - 1, inward: screen.width - inset - 10) { sides.append("trailing") }
        return sides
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
