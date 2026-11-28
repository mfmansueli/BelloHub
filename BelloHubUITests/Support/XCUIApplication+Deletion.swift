//
//  XCUIApplication+Deletion.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Answers Cancel to a deletion question whose confirm button is `confirm`: its Cancel
    /// (`deletionDialog.cancelButton`) when shown, or a tap outside where iOS 26 shows the question as a popover
    /// without one. Waits for the question to close.
    @MainActor
    func cancelDeletion(confirm: String, file: StaticString = #filePath, line: UInt = #line) {
        let cancel = buttons["deletionDialog.cancelButton"]
        if cancel.waitToExist(timeout: 3), cancel.isHittable {
            cancel.tap()
        } else {
            let outside = otherElements["PopoverDismissRegion"]
            if outside.exists {
                outside.tap()
            } else {
                coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
            }
        }
        XCTAssertTrue(buttons[confirm].waitToVanish(timeout: 3), "the question stayed open", file: file, line: line)
    }
}
