//
//  XCUIApplication+Services.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Opens the More tab and, from it, one of the business screens by the identifier of its row.
    @MainActor
    func openBusinessScreen(row identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(staticTexts["home.greeting"].waitToExist(timeout: 10), "no home", file: file, line: line)
        tab(4).tap()
        XCTAssertTrue(buttons[identifier].waitToExist(timeout: 5), "no row \(identifier)", file: file, line: line)
        buttons[identifier].tap()
    }

    /// The first button whose identifier starts with `prefix` and whose label contains `text`. List rows carry the id
    /// of what they show in their identifier, so a test finds the family by prefix and the one it wants by its label.
    @MainActor
    func button(prefix: String, containing text: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS %@", prefix, text)).firstMatch
    }

    /// Drags up until `element` is on screen: a sheet or a list builds only what is near the screen, and a form taller
    /// than the screen has its last controls out of view. The drag starts in the upper half of the screen, because a
    /// swipe that starts low would press a key of the keyboard when it is up.
    @MainActor
    @discardableResult
    func scrollUntilVisible(_ element: XCUIElement, limit: Int = 10) -> Bool {
        var drags = 0
        while !(element.exists && element.isHittable), drags < limit {
            drag(from: 0.5, to: 0.2)
            drags += 1
        }
        return element.exists && element.isHittable
    }

    /// Drags the content down in short steps until the element can be tapped, and no further: inside a sheet, a drag
    /// past the top of the content moves the sheet itself.
    @MainActor
    func scrollUpUntilVisible(_ element: XCUIElement, limit: Int = 12) -> Bool {
        var drags = 0
        while !(element.exists && element.isHittable), drags < limit {
            drag(from: 0.35, to: 0.55)
            drags += 1
        }
        return element.exists && element.isHittable
    }

    /// The one way to add on the screen of a list: Add in its header, or the empty state's button while the list is
    /// empty ("products" for `products.addButton` and `products.empty.addButton`).
    @MainActor
    func addButton(of list: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "identifier IN %@", ["\(list).addButton", "\(list).empty.addButton"]))
            .firstMatch
    }

    @MainActor
    func tapAdd(in list: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = addButton(of: list)
        XCTAssertTrue(button.waitToBeHittable(timeout: 5), "no Add in \(list)", file: file, line: line)
        button.tap()
    }

    /// Drags down until the top of the screen is showing again.
    @MainActor
    func scrollToTop(limit: Int = 8) {
        for _ in 0..<limit { drag(from: 0.25, to: 0.7) }
    }

    /// Drags up to the bottom of a list or form.
    @MainActor
    func scrollToBottom(limit: Int = 8) {
        for _ in 0..<limit { drag(from: 0.6, to: 0.2) }
    }

    /// A short vertical drag on the middle of the screen, between two heights given as a share of the screen's.
    @MainActor
    private func drag(from startShare: CGFloat, to endShare: CGFloat) {
        let start = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: startShare))
        let end = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: endShare))
        start.press(forDuration: 0.05, thenDragTo: end)
    }

    /// Taps the switch of a row. A switch in a row reports the whole row as its frame and its center is the label, so
    /// the tap goes to the trailing edge where the control is (the tests that use it run in a left-to-right language).
    @MainActor
    func flip(_ toggle: XCUIElement) {
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
    }

    /// Goes to Home and opens New appointment from its quick actions, wherever the test was.
    @MainActor
    func openNewAppointmentFromHome(file: StaticString = #filePath, line: UInt = #line) {
        tab(0).tap()
        let newAppointment = buttons["home.quick.newAppointment"]
        XCTAssertTrue(newAppointment.waitToExist(timeout: 10), "no New appointment on Home", file: file, line: line)
        // A button with no frame yet cannot be asked whether it is hittable (CreateAndDeleteUITests, 2026-12-06).
        _ = XCUIElement.poll(timeout: 10) { !newAppointment.frame.isEmpty }
        if !newAppointment.isHittable { swipeUp() }
        newAppointment.tap()
        let serviceRow = buttons["newAppointment.serviceRow"]
        XCTAssertTrue(serviceRow.waitToExist(timeout: 5), "no New appointment", file: file, line: line)
    }
}
