//
//  AvailabilityUITests.swift
//  BelloHubUITests
//

import XCTest

/// SET-06 (wave 5 FT-09): closing a weekday that has a booked visit asks first. The review lists the visit the change
/// leaves out; Cancel keeps her hours as they were. `-uiCalendar -uiCalendarVisits` opens every day 09:00-18:00 and
/// books a visit tomorrow at 11:00 (São Paulo time).
@MainActor
final class AvailabilityUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testClosingADayWithABookedVisitListsItFirst() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiCalendar", "-uiCalendarVisits"]
        )
        app.openMoreRow("more.availabilityRow")
        let weekday = Self.tomorrowWeekday()
        let toggle = app.switches["availability.dayToggle.\(weekday)"]
        XCTAssertTrue(app.scrollUntilExists(toggle), "tomorrow's weekday")

        app.flipSwitch(
            "availability.dayToggle.\(weekday)", opens: app.buttons["availability.review.saveButton"]
        )
        XCTAssertTrue(app.buttons["availability.review.saveButton"].waitForExistence(timeout: 5), "the review opens")
        XCTAssertTrue(
            app.element(withPrefix: "availability.review.visit.").waitForExistence(timeout: 5),
            "tomorrow's visit is listed before the day closes"
        )
        XCTAssertTrue(app.element(withPrefix: "availability.review.move.").exists, "it can be moved from here")

        app.tapButton("availability.review.cancelButton")
        XCTAssertTrue(app.waitUntilGone(app.buttons["availability.review.saveButton"]))
        XCTAssertTrue(app.buttons["availability.day.\(weekday)"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["availability.day.\(weekday)"].isEnabled, "Cancel keeps the day open")
    }

    // MARK: - Helpers

    /// Tomorrow's weekday (1 = Sunday) in the seeded business time zone.
    private static func tomorrowWeekday() -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return calendar.component(.weekday, from: tomorrow)
    }
}
