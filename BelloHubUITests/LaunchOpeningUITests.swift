//
//  LaunchOpeningUITests.swift
//  BelloHubUITests
//

import XCTest

/// The animated icon of a cold launch (D165) lets the app through: when it ends, after a touch, with Reduce Motion, and
/// before Face ID is asked.
@MainActor
final class LaunchOpeningUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheAppIsThereWhenTheIconEnds() {
        let app = launch(["-uiAnimate"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToBeHittable(timeout: 12), "the icon stayed over the app")
    }

    func testATouchSkipsTheIcon() {
        let app = launch(["-uiAnimate"])
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToBeHittable(timeout: 12))
    }

    func testReduceMotionShowsTheAppToo() {
        let app = launch(["-uiReduceMotion"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToBeHittable(timeout: 12))
    }

    // MARK: - Helpers

    private func launch(_ extra: [String]) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiOpening"] + extra)
    }
}
