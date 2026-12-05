//
//  PrototypeWalk+Menus.swift
//  BelloHubUITests
//

import XCTest

/// Menus and the small boxes that open over a screen: saved, then closed again.
extension PrototypeWalk {
    /// Opens a menu or a small box over the screen, saves it and closes it again by tapping beside it.
    @discardableResult
    func peek(_ code: String, _ identifier: String) -> Bool {
        guard tap(identifier) else { return false }
        return peeked(code)
    }

    /// The menu the last tap opened.
    @discardableResult
    func peeked(_ code: String) -> Bool {
        let opened = XCUIElement.poll(timeout: 4) { isMenuOpen }
        if opened { save(code) } else { miss("\(code): no menu") }
        closeMenu()
        return opened
    }

    /// Opens a `FilterMenu` and taps one of its choices: the system draws them without their identifiers, so it goes
    /// by place, 0 being "All" (`filterChoice`).
    @discardableResult
    func filter(_ option: String, at index: Int, in menu: String) -> Bool {
        tap(menu) && tap(app.filterChoice(option, at: index), named: option)
    }

    // MARK: - Private

    private static var widestMenu: CGFloat { 320 }

    private var isMenuOpen: Bool {
        let menu = app.collectionViews.firstMatch
        return menu.exists && menu.frame.width <= Self.widestMenu && menu.frame.height > 0
    }

    /// Taps beside the menu until it is gone: a tap in the status bar never reaches the app, and a menu left open
    /// takes the next tap of the walk (its options were chosen by accident in the second run).
    func closeMenu() {
        strayed()
        let screen = app.windows.firstMatch.frame
        for (dx, dy) in [(0.5, 0.1), (0.5, 0.96), (0.03, 0.5), (0.97, 0.5), (0.5, 0.3)] where isMenuOpen {
            let point = CGPoint(x: screen.width * dx, y: screen.height * dy)
            guard !app.collectionViews.firstMatch.frame.contains(point) else { continue }
            app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: dy)).tap()
            _ = XCUIElement.poll(timeout: 2) { !isMenuOpen }
        }
        if isMenuOpen { miss("a menu stayed open") }
    }
}
