//
//  XCUIApplication+SheetSurface.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// `Palette.bg`, the one background of every screen and sheet, in each theme.
    static let screenBackground = ["dark": ScreenPixels.RGB(hex: 0x0E0E0E), "light": ScreenPixels.RGB(hex: 0xF4F4F3)]

    /// The edges ("leading", "trailing") whose column is not `Palette.bg` over most of the screen's body: from below
    /// the navigation bar to above the bottom bars (an action bar, the tab bar), where only the screen's own background
    /// may be. A sheet's grey showing beside a narrower column is a strip (SHEET-1). `inset` moves the columns in from
    /// the screen's edges: a sheet at a partial height floats a little inside them.
    @MainActor
    func stripSides(in shot: XCUIScreenshot, theme: String, from top: CGFloat = 150, inset: CGFloat = 1) -> [String] {
        let screen = windows.firstMatch.frame
        guard let pixels = ScreenPixels(shot, screenWidth: screen.width),
              let background = Self.screenBackground[theme] else { return ["unreadable"] }
        let height = screen.height - top - 140
        let sides = [("leading", inset), ("trailing", screen.width - inset - 4)]
        return sides.compactMap { side, xPosition in
            let band = CGRect(x: xPosition, y: top, width: 4, height: height)
            let share = pixels.share(in: band, step: 3) { $0.distance(to: background) < 10 }
            return share < 0.9 ? side : nil
        }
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
