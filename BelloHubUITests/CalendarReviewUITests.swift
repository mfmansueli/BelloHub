//
//  CalendarReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of the Calendar tab (D118) to compare with the approved boards: a
/// day with visits (the line under the strip, the dots, a free block, "Remember"), the ⋯ menu, the month calendar, the
/// week, an empty working day (the card that sends her link) and a day off, in dark and light. It only runs when a
/// folder is given, so every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=$PWD/build/screenshots TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/CalendarReviewUITests`.
@MainActor
final class CalendarReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var locales: [String] {
        ProcessInfo.processInfo.environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private static let modes = ["dark", "light"]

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
                    locale: locale,
                    arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"]
                        + (mode == "dark" ? ["-uiDark"] : [])
                )
                _ = app.element("calendar.modePicker").waitToExist(timeout: 10)
                _ = app.calendarVisits.firstMatch.waitToExist(timeout: 10)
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
                app.terminate()
            }
        }
    }

    func testEmptyDayAndDayOff() {
        let rightToLeft = ["ar"]
        for locale in locales {
            for mode in Self.modes {
                let app = XCUIApplication.launchedForUITests(
                    locale: locale,
                    arguments: ["-uiSeed", "onboarded", "-uiTab", "calendar"] + (mode == "dark" ? ["-uiDark"] : [])
                )
                _ = app.element("calendar.modePicker").waitToExist(timeout: 10)
                let isArabic = rightToLeft.contains(locale)
                // The seeds work Monday to Friday in São Paulo: the next working day, then the next day off.
                let working = Self.nextDay(working: true)
                for _ in 0..<working { app.swipeCalendar(forward: true, rightToLeft: isArabic) }
                _ = app.element("calendar.linkCard").waitToExist(timeout: 5)
                save(app, "empty-day-\(mode)-\(locale)")
                let off = Self.nextDay(working: false, after: working)
                for _ in 0..<(off - working) { app.swipeCalendar(forward: true, rightToLeft: isArabic) }
                _ = app.element("calendar.dayOff").waitToExist(timeout: 5)
                save(app, "day-off-\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    // MARK: - Helpers

    /// Days from today to the next day that is (or is not) a working day of the seeds (Monday to Friday).
    private static func nextDay(working: Bool, after: Int = 0) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let today = calendar.startOfDay(for: Date())
        for offset in (after + 1)...(after + 8) {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            if (2...6).contains(calendar.component(.weekday, from: day)) == working { return offset }
        }
        return after
    }

    /// A menu or a popover closes with a tap outside it: on the title, which does nothing by itself.
    private func dismissOverlay(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.08, dy: 0.08)).tap()
        _ = app.element("calendar.modePicker").waitToExist(timeout: 3)
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
