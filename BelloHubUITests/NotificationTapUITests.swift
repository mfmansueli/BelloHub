//
//  NotificationTapUITests.swift
//  BelloHubUITests
//

import XCTest

/// T1: a notification tapped on a cold start waits for the unlock and opens its item. XCUITest cannot tap a real
/// notification, so `-uiNotificationTap` hands the app the route the AppDelegate would.
@MainActor
final class NotificationTapUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAWaitlistPushTappedOnAColdStartOpensTheWaitlist() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures", "-uiNotificationTap", "waitlist"]
        )

        XCTAssertTrue(app.element("waitlist.openTime").waitForExistence(timeout: 10), "the waitlist did not open")
    }
}
