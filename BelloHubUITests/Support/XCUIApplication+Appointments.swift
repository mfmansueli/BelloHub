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

    /// Scrolls the visit detail until this button is on screen, then taps it.
    @MainActor
    func scrollToAndTap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = buttons[identifier].firstMatch
        XCTAssertTrue(button.waitToExist(timeout: 8), "no button \(identifier)", file: file, line: line)
        var swipes = 0
        while !button.isHittable || isBehindPinnedAction(button), swipes < 8 {
            swipeUp()
            swipes += 1
        }
        button.tap()
    }

    /// The visit's main action is pinned over the page: a button scrolled behind it still counts as hittable, and the
    /// tap would land on the pinned one (a long "Before you start" put Message there).
    private func isBehindPinnedAction(_ button: XCUIElement) -> Bool {
        ["registerVisit", "continueRecord", "openRecord", "complete", "bookAgain"].contains { action in
            let identifier = "appointment.\(action)Button"
            let pinned = buttons[identifier].firstMatch
            guard identifier != button.identifier, pinned.exists else { return false }
            return pinned.frame.intersects(button.frame)
        }
    }
}
