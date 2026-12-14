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

    /// Scrolls until this button is on screen, down the page first and then back up the visit detail (the round actions
    /// are at its top), then taps it. It scrolls up only inside the detail itself: a swipe down on a sheet closes it.
    @MainActor
    func scrollToAndTap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = buttons[identifier].firstMatch
        XCTAssertTrue(button.waitToExist(timeout: 8), "no button \(identifier)", file: file, line: line)
        var swipes = 0
        // A row wholly below the window is swiped to without asking isHittable: on the iOS 27 runtime that question
        // fails the test ("Activation point invalid") instead of answering false. A long evening Home put it there.
        while !windows.firstMatch.frame.intersects(button.frame) || !button.isHittable || isBehindPinnedAction(button),
              swipes < 8 {
            swipeUp()
            swipes += 1
        }
        let detail = scrollViews["appointment.detail"].firstMatch
        while !button.isHittable || isBehindPinnedAction(button), swipes < 24, detail.exists, detail.isHittable {
            detail.swipeDown()
            swipes += 1
        }
        button.tap()
    }

    /// The visit's main step is pinned over the page: a button scrolled behind it still counts as hittable, and the
    /// tap would land on the pinned one (a long "Before you start" put Message there).
    private func isBehindPinnedAction(_ button: XCUIElement) -> Bool {
        ["registerVisit", "continueRecord", "openRecord", "complete", "bookAgain"].contains { action in
            let identifier = "appointment.\(action)Button"
            let pinned = buttons[identifier].firstMatch
            // The record and Completed are round ones too: only what stands at the foot is the pinned one.
            guard identifier != button.identifier, pinned.exists, pinned.frame.midY > frame.height * 0.7
            else { return false }
            return pinned.frame.intersects(button.frame)
        }
    }
}
