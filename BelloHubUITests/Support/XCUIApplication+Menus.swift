//
//  XCUIApplication+Menus.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// An item of a menu or context menu, as a live query: its accessibility identifier, or its English label when iOS
    /// does not pass the SwiftUI identifier to the button it draws (tests that use the label run in English). Both are
    /// asked for in one predicate, so every look takes a fresh snapshot and finds whichever the system drew, a button
    /// or a menu item. Looking for the identifier first for a while and only then for the label once let a menu that
    /// showed "Reschedule" slip between the two looks (CalendarUITests, TZ=Asia/Tokyo, 2026-11-29).
    @MainActor
    func menuItem(_ identifier: String, englishLabel: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(
            format: "(elementType == %d OR elementType == %d) AND (identifier == %@ OR label == %@)",
            XCUIElement.ElementType.button.rawValue, XCUIElement.ElementType.menuItem.rawValue,
            identifier, englishLabel
        )).firstMatch
    }

    /// An item found by its identifier or its words in any of several languages (a walk that runs per locale).
    @MainActor
    func menuItem(_ identifier: String, labels: [String]) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(
            format: "(elementType == %d OR elementType == %d) AND (identifier == %@ OR label IN %@)",
            XCUIElement.ElementType.button.rawValue, XCUIElement.ElementType.menuItem.rawValue,
            identifier, labels
        )).firstMatch
    }

    /// An item whose words end with a number ("To see 2"): its identifier, or what its label starts with.
    @MainActor
    func menuItem(_ identifier: String, labelPrefix: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(
            format: "(elementType == %d OR elementType == %d) AND (identifier == %@ OR label BEGINSWITH %@)",
            XCUIElement.ElementType.button.rawValue, XCUIElement.ElementType.menuItem.rawValue,
            identifier, labelPrefix
        )).firstMatch
    }

    /// Opens the menu behind the `trigger` button, chooses an item and waits for what it opens. A tap that lands while
    /// the menu is still growing out of its button does nothing (CalendarUITests, 2026-11-29: the ⋯ menu stayed open
    /// over "Block time" after the tap), so a menu still showing the item is tapped again and a closed one opened
    /// again, three tries at most.
    @MainActor
    func chooseMenuItem(
        _ identifier: String, englishLabel: String, from trigger: String, opens target: XCUIElement,
        timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line
    ) {
        let item = menuItem(identifier, englishLabel: englishLabel)
        for _ in 0 ..< 3 {
            if !item.exists { tapButton(trigger, file: file, line: line) }
            guard item.waitToBeHittable(timeout: 5) else { continue }
            item.tap()
            if target.waitToExist(timeout: timeout) { return }
        }
        XCTFail("\(identifier) from \(trigger) did not open \(target.identifier)", file: file, line: line)
    }

    /// Long-presses `target` until its context menu offers the item, then chooses it. The press is tried twice: a press
    /// that lands while the page is still settling (the day pager, a scroll that just ended) opens no menu.
    @MainActor
    func chooseContextMenuItem(
        _ identifier: String, englishLabel: String, on target: XCUIElement, before press: () -> Void = {},
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let item = menuItem(identifier, englishLabel: englishLabel)
        for _ in 0 ..< 2 {
            press()
            target.press(forDuration: 1.2)
            if item.waitToBeHittable(timeout: 6) {
                item.tap()
                return
            }
            // No item: close whatever opened (a menu without it, or nothing) before pressing again.
            coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        XCTFail("no menu item \(identifier)", file: file, line: line)
    }
}
