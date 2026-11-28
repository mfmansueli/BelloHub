//
//  LaunchUITests.swift
//  BelloHubUITests
//

import XCTest

@MainActor
final class LaunchUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testFirstLaunchShowsTheWelcome() {
        let app = XCUIApplication.launchedForUITests()

        XCTAssertTrue(app.staticTexts["welcome.headline"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["signIn.appleButton"].exists)
        XCTAssertTrue(app.buttons["welcome.phoneButton"].exists)
    }

    func testASetUpWorkspaceOpensOnTheHomeScreen() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])

        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        XCTAssertEqual(app.tabBars.buttons.count, 5)
    }
}
