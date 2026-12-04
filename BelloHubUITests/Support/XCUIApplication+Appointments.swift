//
//  XCUIApplication+Appointments.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Launches on the list of the two seeded visits (`-uiRoute appointments`), which push the real visit detail.
    /// `toastHold` keeps every toast up long enough to read it and tap its button (`-uiToastHold`).
    @MainActor
    static func launchedOnAppointments(
        locale: String? = nil, largestText: Bool = false, toastHold: Bool = false
    ) -> XCUIApplication {
        launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "appointments", "-uiRoute", "appointments"] + (toastHold ? ["-uiToastHold"] : [])
        )
    }

    /// Scrolls the visit detail until this button is on screen, down the page first and then back up (the round actions
    /// are at its top), then taps it.
    @MainActor
    func scrollToAndTap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = buttons[identifier].firstMatch
        XCTAssertTrue(button.waitToExist(timeout: 8), "no button \(identifier)", file: file, line: line)
        var swipes = 0
        while !button.isHittable, swipes < 8 {
            swipeUp()
            swipes += 1
        }
        while !button.isHittable, swipes < 24 {
            swipeDown()
            swipes += 1
        }
        button.tap()
    }
}
