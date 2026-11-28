//
//  XCUIApplication+SegmentedChoice.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The two forms of the shared segmented choice (`SegmentedChoiceRow`, SEG-1): the system segments while every
    /// word fits whole, otherwise the menu row, whose container is `<identifier>.menu`. Both carry `identifier`.
    enum SegmentedChoiceForm: Equatable {
        case segments
        case menu
    }

    /// Which form the choice shows, waiting up to `timeout` for either; nil when neither came.
    @MainActor
    func segmentedChoiceForm(_ identifier: String, timeout: TimeInterval = 5) -> SegmentedChoiceForm? {
        let segments = segmentedControls[identifier]
        let menu = descendants(matching: .any)["\(identifier).menu"]
        guard XCUIElement.poll(timeout: timeout, { segments.exists || menu.exists }) else { return nil }
        return segments.exists ? .segments : .menu
    }

    /// Picks option `index` (in the order the choice lists them, in every language) of a shared segmented choice,
    /// in whichever form it shows: a tap on the segment, or the menu row and then its item.
    @MainActor
    func chooseSegment(_ identifier: String, index: Int, file: StaticString = #filePath, line: UInt = #line) {
        switch segmentedChoiceForm(identifier) {
        case .segments:
            segmentedControls[identifier].buttons.element(boundBy: index).tap()
        case .menu:
            let row = buttons[identifier].firstMatch
            XCTAssertTrue(row.waitToBeHittable(timeout: 5), "\(identifier): no menu row", file: file, line: line)
            row.tap()
            // The menu lists the options in order, as buttons of the popover's collection view.
            let item = collectionViews.buttons.element(boundBy: index)
            XCTAssertTrue(item.waitToExist(timeout: 5), "\(identifier): no option \(index)", file: file, line: line)
            item.tap()
            XCTAssertTrue(item.waitToVanish(timeout: 5), "\(identifier): the menu stayed open", file: file, line: line)
        case nil:
            XCTFail("no segmented choice \(identifier)", file: file, line: line)
        }
    }
}
