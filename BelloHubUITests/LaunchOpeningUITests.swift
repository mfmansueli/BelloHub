//
//  LaunchOpeningUITests.swift
//  BelloHubUITests
//

import XCTest

/// The animated icon of a cold launch (D165) lets the app through: when it ends, after a touch and with Reduce Motion.
@MainActor
final class LaunchOpeningUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheAppIsThereWhenTheIconEnds() {
        let app = launch(["-uiAnimate"])
        assertTheAppAnswers(app)
    }

    func testATouchSkipsTheIcon() {
        let app = launch(["-uiAnimate"])
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        assertTheAppAnswers(app)
    }

    func testReduceMotionShowsTheAppToo() {
        let app = launch(["-uiReduceMotion"])
        assertTheAppAnswers(app)
    }

    // MARK: - Helpers

    private func launch(_ extra: [String]) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiOpening"] + extra)
    }

    /// The icon leaves by itself and the screen under it takes a touch.
    private func assertTheAppAnswers(_ app: XCUIApplication) {
        let opening = app.descendants(matching: .any)["launch.opening"]
        XCTAssertTrue(opening.waitToVanish(timeout: 12), "the icon stayed over the app")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openClientsTab()
        XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 10), "the app did not answer")
    }
}
