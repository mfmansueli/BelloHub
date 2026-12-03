//
//  XCUIApplication+ChoiceList.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Picks one row of a pushed choice list (D108): taps the form's row `link`, scrolls the list to `row` and taps
    /// it. A single choice returns to the form, so this waits for `link` again.
    @MainActor
    func choose(_ row: String, from link: String, file: StaticString = #filePath, line: UInt = #line) {
        tapButton(link, file: file, line: line)
        let option = buttons[row]
        XCTAssertTrue(scrollUntilVisible(option), "no row \(row)", file: file, line: line)
        option.tap()
        XCTAssertTrue(buttons[link].waitToExist(timeout: 5), "back on the form", file: file, line: line)
    }

    /// Types into the open list's system search, when the list is long enough to have one (8 options or more).
    @MainActor
    func searchList(_ text: String) {
        guard let search = openSearch() else { return }
        search.typeText(text)
    }

    /// Opens the system search behind the bar's magnifying glass (`belloSearch`) and returns its field; nil when the
    /// screen has no search. The system names its button in the interface's language and gives it no identifier.
    @MainActor
    func openSearch() -> XCUIElement? {
        let names = ["Search", "Buscar", "Pesquisar", "Cerca", "Rechercher", "Suchen", "Suche", "بحث"]
        let button = navigationBars.buttons.matching(NSPredicate(format: "label IN %@", names)).firstMatch
        let field = searchFields.firstMatch
        if button.waitToExist(timeout: 3), button.isHittable { button.tap() }
        guard field.waitToExist(timeout: 3) else { return nil }
        field.tap()
        return field
    }

    /// Picks a segment of a segmented choice (`SegmentedChoiceRow`, rule 3 of D108) by its position: the system draws
    /// the segments and does not pass them identifiers. In a long language the same choice may be the segment grid or
    /// the menu row (SEG-1, SEG-2): `chooseSegment` picks it there.
    @MainActor
    func selectSegment(_ index: Int, in identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        if let form = segmentedChoiceForm(identifier, timeout: 10), form != .segments {
            dismissKeyboard()
            chooseSegment(identifier, index: index, file: file, line: line)
            return
        }
        let control = segmentedControls[identifier].firstMatch
        XCTAssertTrue(control.waitToExist(timeout: 10), "no segmented \(identifier)", file: file, line: line)
        dismissKeyboard()
        scrollAboveBottomBar(control)
        let segment = control.buttons.element(boundBy: index)
        segment.tap()
        XCTAssertTrue(segment.isSelected, "segment \(index) of \(identifier) not chosen", file: file, line: line)
    }

    /// A row of the open choice list, scrolled into view (a list builds only the rows near the screen). It scrolls
    /// down only, so ask for rows in the list's order.
    @MainActor
    func choiceRow(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        let row = buttons[identifier]
        XCTAssertTrue(scrollUntilVisible(row), "no row \(identifier)", file: file, line: line)
        return row
    }
}
