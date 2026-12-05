//
//  XCUIApplication+Clients.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The Clients tab is the second one in the system tab bar.
    @MainActor
    func openClientsTab() {
        let tab = tab(1)
        XCTAssertTrue(tab.waitToExist(timeout: 5), "no Clients tab")
        tab.tap()
    }

    /// Opens Import from the Clients tab: the empty list offers it, and with clients it is the first row of Add client.
    @MainActor
    func openImportFromClients(emptyTimeout: TimeInterval = 5) {
        let empty = buttons["clients.empty.importButton"]
        if empty.waitToExist(timeout: emptyTimeout) {
            bringIntoView(empty)
            tapButton("clients.empty.importButton")
        } else {
            tapButton("clients.addButton")
            tapButton("newClient.importRow")
        }
    }

    /// Client rows are identified by `clients.row.<id>`; a test does not know the id, so it asks for the prefix.
    @MainActor
    var clientRows: XCUIElementQuery {
        descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'clients.row.'"))
    }

    /// Waits for a client row, scrolling the list when none is in the tree. At AX5 the cards above the list (the
    /// registrations line, the win-back card) fill the screen, and the list is lazy: its rows are only in the tree
    /// once they are scrolled near the screen.
    @MainActor
    func waitForClientRow(timeout: TimeInterval = 5) -> Bool {
        if clientRows.firstMatch.waitToExist(timeout: timeout) { return true }
        for _ in 0..<4 {
            swipeUp()
            if clientRows.firstMatch.waitToExist(timeout: 2) { return true }
        }
        return false
    }

    /// Replaces what is in a text field: puts the cursor at its end and deletes every character before typing.
    @MainActor
    func replaceText(
        inField identifier: String, with text: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let field = textFields[identifier]
        XCTAssertTrue(field.waitToExist(timeout: 5), "no field \(identifier)", file: file, line: line)
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        let current = (field.value as? String) ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        field.typeText(text)
    }

    /// The back button of the navigation bar (the first button on its leading edge).
    @MainActor
    func goBack() {
        let back = navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(back.waitToExist(timeout: 5), "no back button")
        back.tap()
    }
}
