//
//  NotificationSettingsUITests.swift
//  BelloHubUITests
//

import XCTest

/// SET-02: the New bookings and Cancellations switches are back (the server's pushes follow them), with the line that
/// says what always reaches her, and her choice stays when she comes back to the screen.
@MainActor
final class NotificationSettingsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testBookingAlertSwitchesKeepHerChoice() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 8))
        app.tab(4).tap()
        openNotifications(app)

        let newBookings = app.switches["notificationSettings.newBookingsSwitch"]
        XCTAssertTrue(newBookings.waitForExistence(timeout: 5))
        XCTAssertTrue(app.switches["notificationSettings.cancellationsSwitch"].exists)
        XCTAssertTrue(app.element("notificationSettings.fromPageNote").exists)
        XCTAssertEqual(switchValue(newBookings), "1")

        app.flipSwitch("notificationSettings.newBookingsSwitch")
        XCTAssertEqual(switchValue(newBookings), "0")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        openNotifications(app)
        XCTAssertTrue(newBookings.waitForExistence(timeout: 5))
        XCTAssertEqual(switchValue(newBookings), "0", "her choice is kept")
        XCTAssertEqual(switchValue(app.switches["notificationSettings.cancellationsSwitch"]), "1")
    }

    // MARK: - Helpers

    private func openNotifications(_ app: XCUIApplication) {
        XCTAssertTrue(app.buttons["more.notificationsRow"].waitForExistence(timeout: 5))
        app.bringIntoView(app.buttons["more.notificationsRow"])
        app.tapButton("more.notificationsRow")
    }

    /// The row's own control carries the value when the row wraps it.
    private func switchValue(_ toggle: XCUIElement) -> String? {
        let control = toggle.switches.firstMatch
        return (control.exists ? control.value : toggle.value) as? String
    }
}
