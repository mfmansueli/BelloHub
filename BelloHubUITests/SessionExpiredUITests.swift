//
//  SessionExpiredUITests.swift
//  BelloHubUITests
//

import XCTest

/// ENTRY-ACCOUNT-10: when the server ends the session, the app offers the sign-in again over the app; "Not now" keeps
/// her working on this iPhone.
@MainActor
final class SessionExpiredUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAnEndedSessionOffersTheSignInAndNotNowKeepsTheApp() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSessionExpired"])

        XCTAssertTrue(app.element("sessionExpired.title").waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["sessionExpired.appleButton"].exists)
        app.tapButton("sessionExpired.notNowButton")

        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.element("sessionExpired.title").exists)
    }
}
