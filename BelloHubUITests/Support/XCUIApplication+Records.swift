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
    /// The note field with this identifier. The field's frame and its text view can share the identifier, and only the
    /// text view takes the typing and holds the words (the frame's value is empty).
    func noteField(_ identifier: String) -> XCUIElement {
        let matches = descendants(matching: .any).matching(identifier: identifier)
        let editable = matches.matching(NSPredicate(
            format: "elementType IN %@",
            [XCUIElement.ElementType.textView.rawValue, XCUIElement.ElementType.textField.rawValue]
        )).firstMatch
        return editable.waitToExist(timeout: 10) ? editable : matches.firstMatch
    }

    func typeIntoNote(_ text: String, identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = noteField(identifier)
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

    /// Switches the client record to one of its sections (0 History, 1 Photos, 2 Information, 3 Documents). Where a
    /// section's word does not fit its segment (a long language, a narrow iPhone, the accessibility sizes) the switch
    /// takes two rows, or the menu row past that, so the section is picked by its position in any form (SEG-1, SEG-2).
    @MainActor
    func showRecordSection(_ index: Int, file: StaticString = #filePath, line: UInt = #line) {
        chooseSegment("clientRecord.sections", index: index, file: file, line: line)
    }

    /// Edit client is in the record's menu (D161).
    @MainActor
    func openClientEdit(file: StaticString = #filePath, line: UInt = #line) {
        tapButton("clientRecord.menu", file: file, line: line)
        tapButton("clientRecord.menu.edit", file: file, line: line)
    }

    /// Chooses an option of a filter menu, which sits at the end of a section's title.
    @MainActor
    func chooseFilter(
        _ option: String, at index: Int, in menu: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        scrollUntilHittable(buttons[menu].firstMatch)
        tapButton(menu, file: file, line: line)
        let choice = filterChoice(option, at: index)
        XCTAssertTrue(choice.waitToBeHittable(timeout: 5), "no \(option) in the filter", file: file, line: line)
        choice.tap()
    }

    /// A choice of an open `FilterMenu`. The system may draw a picker's choices without their identifiers: then by
    /// place, 0 being "All".
    @MainActor
    func filterChoice(_ option: String, at index: Int) -> XCUIElement {
        let named = buttons[option]
        return named.waitToExist(timeout: 2) ? named : collectionViews.buttons.element(boundBy: index)
    }

    /// The lists of what she remembers (allergies and the rest): from the row on About, or from Add while it is empty.
    @MainActor
    func openKnowledgeLists(file: StaticString = #filePath, line: UInt = #line) {
        let row = buttons["clientProfile.knowledge.allergies"]
        if row.waitToExist(timeout: 2) {
            scrollUntilHittable(row)
            row.tap()
        } else {
            scrollUntilHittable(buttons["clientRecord.about.add"].firstMatch)
            tapButton("clientRecord.about.add", file: file, line: line)
            tapButton("clientRecord.about.add.allergies", file: file, line: line)
        }
        XCTAssertTrue(element("clientKnowledge.lists").waitToExist(timeout: 10), "no lists", file: file, line: line)
    }
}
