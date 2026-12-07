//
//  WelcomeLoopUITests.swift
//  BelloHubUITests
//

import XCTest

/// The welcome loop (D194): it moves on its own, its pause button holds it where it is and plays it again (WCAG
/// 2.2.2), and with Reduce Motion it shows a still that does not move. Read through the `-uiMarkWelcomeLoop` marker,
/// whose label says the mode, whether it plays and the moment shown.
@MainActor
final class WelcomeLoopUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheLoopPlaysAndItsButtonPausesIt() {
        let app = XCUIApplication.launchedForUITests(locale: "en", arguments: ["-uiAnimate", "-uiMarkWelcomeLoop"])
        let state = app.element("welcome.loop.state")
        XCTAssertTrue(state.waitToExist(timeout: 5))
        XCTAssertTrue(waitFor(state, toContain: "moving playing"), "the loop does not play: \(state.label)")
        let pause = app.buttons["welcome.loop.pause"]
        XCTAssertEqual(pause.label, "Pause the animation")
        pause.tap()
        XCTAssertTrue(waitFor(state, toContain: "moving paused"), "the button did not pause it: \(state.label)")
        XCTAssertEqual(pause.label, "Play the animation")
        let held = state.label
        // Proves that nothing moves while paused, so it waits on purpose (the rule's exception).
        sleep(2)
        XCTAssertEqual(state.label, held, "the paused loop moved")
        keepScreenshot(app, named: "welcome-loop-paused")
        pause.tap()
        XCTAssertTrue(waitFor(state, toContain: "moving playing"), "the button did not play it again")
    }

    func testReduceMotionShowsAStillThatDoesNotMove() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-uiReduceMotion", "-uiMarkWelcomeLoop"]
        )
        let state = app.element("welcome.loop.state")
        XCTAssertTrue(state.waitToExist(timeout: 5))
        XCTAssertTrue(state.label.hasPrefix("stills"), "Reduce Motion still moves: \(state.label)")
        XCTAssertTrue(state.label.hasSuffix(" 1.8"), "not the first still: \(state.label)")
        XCTAssertTrue(app.buttons["welcome.loop.pause"].exists, "the pause button is gone")
        keepScreenshot(app, named: "welcome-loop-still")
    }

    // MARK: - Helpers

    /// Waits until the marker's label contains `text`.
    private func waitFor(_ element: XCUIElement, toContain text: String, timeout: TimeInterval = 5) -> Bool {
        XCUIElement.poll(timeout: timeout) { element.label.contains(text) }
    }
}
