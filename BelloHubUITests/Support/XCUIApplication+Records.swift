//
//  XCUIApplication+Records.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The record the seed locked two days ago (`RecordUITestSeeding.lockedRecordID`).
    static let lockedRecordID = "C0FFEE00-0000-4000-8000-00000000A001"

    /// Launches on the record history (4.7) of the seeded client Ana Costa, with `-uiRecords`: one locked record with a
    /// correction, one open record and one incident.
    @MainActor
    static func launchedOnRecordHistory(locale: String? = nil, largestText: Bool = false) -> XCUIApplication {
        launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "recordHistory"]
        )
    }

    /// Launches on the AI settings (7.5) of the seeded professional.
    @MainActor
    static func launchedOnAISettings(locale: String? = nil, largestText: Bool = false) -> XCUIApplication {
        launchedForUITests(
            locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded", "-uiRoute", "aiSettings"]
        )
    }

    /// Launches on the app with Ana Costa's records seeded and opens her client record from the Clients tab.
    @MainActor
    static func launchedOnSeededProfile(
        locale: String? = nil, largestText: Bool = false, arguments: [String] = []
    ) -> XCUIApplication {
        let app = launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"] + arguments
        )
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15), "no client row")
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no profile")
        return app
    }

    /// Types into a multi-line note field (a vertical `TextField`), replacing nothing: the cursor goes to the end.
    @MainActor
    func typeIntoNote(_ text: String, identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        // The field's frame and its text view can share the identifier; typing goes to the one that takes focus.
        let matches = descendants(matching: .any).matching(identifier: identifier)
        let editable = matches.matching(NSPredicate(
            format: "elementType IN %@",
            [XCUIElement.ElementType.textView.rawValue, XCUIElement.ElementType.textField.rawValue]
        )).firstMatch
        let field = editable.waitToExist(timeout: 10) ? editable : matches.firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 2), "no note field \(identifier)", file: file, line: line)
        scrollAboveBottomBar(field)
        // A tap at the center put the cursor before the text ("on the left cheekSwelling"); a tap in the empty space
        // after the last line puts it at the end.
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.9)).tap()
        field.typeText(text)
        dismissKeyboard()
    }

    /// Opens the client record's actions menu and picks one item, then waits for the screen it opens. At AX5 the menu
    /// is taller than the screen and its last items (Export) are only in the tree once the menu has scrolled.
    @MainActor
    func chooseRecordMenuItem(
        _ identifier: String, expecting expected: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        tapButton("clientRecord.menu", file: file, line: line)
        let item = buttons[identifier].firstMatch
        for _ in 0..<3 where !item.waitToExist(timeout: 2) {
            collectionViews.firstMatch.swipeUp()
        }
        tapButton(identifier, file: file, line: line)
        XCTAssertTrue(element(expected).waitToExist(timeout: 10), "\(identifier) did not show \(expected)",
                      file: file, line: line)
    }

    /// Switches the client record to one of its sections (0 History, 1 Photos, 2 Information, 3 Documents). At the
    /// accessibility sizes the switch is a menu, so the section is picked by its position in the menu.
    @MainActor
    func showRecordSection(_ index: Int, file: StaticString = #filePath, line: UInt = #line) {
        let segmented = segmentedControls["clientRecord.sections"]
        if segmented.waitToExist(timeout: 5) {
            segmented.buttons.element(boundBy: index).tap()
            return
        }
        let menu = buttons["clientRecord.sections"].firstMatch
        XCTAssertTrue(menu.waitToExist(timeout: 5), "no section switch", file: file, line: line)
        menu.tap()
        // The menu lists the sections in order, as buttons of the popover's collection view.
        collectionViews.buttons.element(boundBy: index).tap()
    }
}
