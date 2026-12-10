//
//  DeletedElsewhereUITests.swift
//  BelloHubUITests
//

import XCTest

/// L3 (docs/plans/multi-device-2026-12.md): when her account was deleted on another device, this one shows "Account
/// deleted on another device" instead of the app, and Got it goes to the start.
@MainActor
final class DeletedElsewhereUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAnAccountDeletedElsewhereSaysSoAndGotItGoesToTheStart() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDeletedElsewhere"])

        let screen = app.element("deletedElsewhere.screen")
        XCTAssertTrue(screen.waitToExist(timeout: 10), "the notice is missing")
        XCTAssertFalse(app.staticTexts["home.greeting"].exists, "the app stays closed")
        app.tapButton("deletedElsewhere.doneButton")

        XCTAssertTrue(app.buttons["welcome.phoneButton"].waitToExist(timeout: 10)
            || app.element("welcome.headline").waitToExist(timeout: 2), "Got it did not go to the start")
        XCTAssertFalse(screen.exists)
    }
}
