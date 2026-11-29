//
//  CalendarReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of the Calendar tab (D118) to compare with the approved boards: a
/// day with visits (the line under the strip, the dots, a free block, "Remember"), the ⋯ menu, the month calendar, the
/// week (and its end), an empty working day (the card that sends her link) and a day off, in dark and light. It only
/// runs when a folder is given, so every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/CalendarReviewUITests`. `TEST_RUNNER_SCREENSHOT_LARGEST_TEXT=1` shoots the same
/// screens at the largest text size (AX5), named with `-ax5`.
@MainActor
final class CalendarReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var locales: [String] {
        ProcessInfo.processInfo.environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private static let modes = ["dark", "light"]

    private var largestText: Bool { ProcessInfo.processInfo.environment["SCREENSHOT_LARGEST_TEXT"] == "1" }

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testDayWithVisitsMenuMonthAndWeek() {
        for locale in locales {
            for mode in Self.modes {
                let app = XCUIApplication.launchedForUITests(
                    locale: locale, largestText: largestText,
                    arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"]
                        + (mode == "dark" ? ["-uiDark"] : [])
                )
                _ = app.element("calendar.modePicker").waitToExist(timeout: 10)
                _ = app.calendarVisits.firstMatch.waitToExist(timeout: 10)
                _ = app.buttons["calendar.newButton"].waitToBeHittable(timeout: 5)
                // The day opens an hour before now: back to its first hours, where the seeded visits are.
                app.swipeDown()
                save(app, "day-visits-\(mode)-\(locale)")

                app.tapButton("calendar.moreMenu")
                _ = app.buttons["calendar.blockListButton"].waitToExist(timeout: 5)
                save(app, "menu-\(mode)-\(locale)")
                dismissOverlay(app)

                app.tapButton("calendar.monthButton")
                _ = app.datePickers.firstMatch.waitToExist(timeout: 5)
                save(app, "month-\(mode)-\(locale)")
                dismissOverlay(app)

                app.chooseSegment("calendar.modePicker", index: 1)
                _ = app.element("calendar.week.dayViewButton").waitToExist(timeout: 8)
                save(app, "week-\(mode)-\(locale)")
                // The end of the week, scrolled up: the way back to the day view clears the tab bar.
                app.swipeUp()
                save(app, "week-end-\(mode)-\(locale)")
                // Back to the top: at the largest text Day or Week scrolls away with the page.
                app.swipeDown()

                // Tomorrow Camila comes alone: her block has room for "Remember", the note from her last visit.
                app.chooseSegment("calendar.modePicker", index: 0)
                app.swipeCalendar(forward: true, rightToLeft: locale == "ar")
                _ = app.calendarVisits.firstMatch.waitToExist(timeout: 8)
                app.swipeDown()
                save(app, "day-remember-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    func testEmptyDayAndDayOff() {
        let rightToLeft = ["ar"]
        for locale in locales {
            for mode in Self.modes {
                let app = XCUIApplication.launchedForUITests(
                    locale: locale, largestText: largestText,
                    arguments: ["-uiSeed", "onboarded", "-uiTab", "calendar"] + (mode == "dark" ? ["-uiDark"] : [])
                )
                _ = app.element("calendar.modePicker").waitToExist(timeout: 10)
                let isArabic = rightToLeft.contains(locale)
                // The seeds work Monday to Friday in São Paulo: the next working day, then the next day off.
                let working = SeedWorkingDays.next(working: true).offset
                for _ in 0..<working { app.swipeCalendar(forward: true, rightToLeft: isArabic) }
                _ = app.element("calendar.linkCard").waitToExist(timeout: 5)
                waitToRest(app.element("calendar.linkCard"), in: app)
                save(app, "empty-day-\(mode)-\(locale)")
                let off = SeedWorkingDays.next(working: false, after: working).offset
                for _ in 0..<(off - working) { app.swipeCalendar(forward: true, rightToLeft: isArabic) }
                _ = app.element("calendar.dayOff").waitToExist(timeout: 5)
                waitToRest(app.element("calendar.dayOff"), in: app)
                save(app, "day-off-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    /// A menu or a popover closes with a tap outside it, which does nothing else: low on the screen, above the tab bar.
    /// Not on the title: at the largest text the ⋯ menu covers it, and the tap landed in the menu.
    private func dismissOverlay(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.84)).tap()
        _ = app.element("calendar.modePicker").waitToExist(timeout: 3)
    }

    /// Waits until `element` lies across the screen, so a shot taken after a swipe never catches two pages.
    private func waitToRest(_ element: XCUIElement, in app: XCUIApplication) {
        let screen = app.windows.firstMatch.frame
        let rested = XCUIElement.poll(timeout: 4) {
            element.exists && element.frame.minX >= screen.minX - 1 && element.frame.maxX <= screen.maxX + 1
        }
        XCTAssertTrue(rested, "\(element.identifier) did not come to rest on the screen")
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let file = largestText ? "\(name)-ax5" : name
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(file).png"))
    }
}
