//
//  WelcomeUITests.swift
//  BelloHubUITests
//

import XCTest

/// Welcome (1.1, D114, D194): at the default size the loop, its caption, the headline and both ways in share one
/// plane, in the order VoiceOver reads them, and the loop's stage is decorative (one summary, then its pause button);
/// at AX3 the screen scrolls and keeps the headline and the buttons.
@MainActor
final class WelcomeUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheLoopTheHeadlineAndBothWaysInShareOnePlane() {
        let app = XCUIApplication.launchedForUITests(locale: "en")
        let headline = app.staticTexts["welcome.headline"]
        XCTAssertTrue(headline.waitToExist(timeout: 5))
        let apple = app.buttons["signIn.appleButton"].firstMatch
        let phone = app.buttons["welcome.phoneButton"]
        XCTAssertTrue(apple.exists && phone.exists)
        let loop = app.element("welcome.loop")
        let pause = app.buttons["welcome.loop.pause"]
        XCTAssertTrue(loop.exists && pause.exists, "no loop summary or pause button")
        XCTAssertLessThanOrEqual(loop.frame.maxY, headline.frame.minY + 1, "the caption is not above the headline")
        XCTAssertLessThanOrEqual(headline.frame.maxY, apple.frame.minY, "the headline is not above Sign in with Apple")
        // Rounded: the frame comes back as 43.99999… for a 44-point button.
        XCTAssertGreaterThanOrEqual(pause.frame.width.rounded(), 44)
        XCTAssertGreaterThanOrEqual(pause.frame.height.rounded(), 44)
        XCTAssertTrue(appleCanBeTapped(app) && phone.isHittable)
        XCTAssertEqual(apple.frame.height, phone.frame.height, accuracy: 1, "the Apple capsule is not button height")
        let sample = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa"))
        XCTAssertEqual(sample.count, 0, "VoiceOver reads the decorative stage")
        keepScreenshot(app, named: "welcome-en-default")
    }

    /// The text grows past the screen: the content scrolls under the pinned buttons and the headline comes into view
    /// whole above them; nothing is cut or shrunk.
    func testAtAX3TheScreenScrollsAndKeepsTheHeadline() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        )
        XCTAssertTrue(app.element("welcome.loop").waitToExist(timeout: 5))
        XCTAssertTrue(appleCanBeTapped(app))
        keepScreenshot(app, named: "welcome-en-AX3-top")
        let headline = app.staticTexts["welcome.headline"]
        XCTAssertTrue(app.scrollUntilExists(headline), "the headline never came into the tree")
        let apple = app.buttons["signIn.appleButton"].firstMatch
        app.bringIntoView(headline, clearOf: apple)
        XCTAssertLessThanOrEqual(headline.frame.maxY, apple.frame.minY, "the headline stays above the buttons")
        XCTAssertGreaterThanOrEqual(headline.frame.minY, 0)
        keepScreenshot(app, named: "welcome-en-AX3-end")
    }

    // MARK: - Helpers

    /// In a UI-test launch a transparent button with the same identifier covers Apple's (`UITestAppleOverlay`), and
    /// only that one answers taps.
    private func appleCanBeTapped(_ app: XCUIApplication) -> Bool {
        app.buttons.matching(identifier: "signIn.appleButton").allElementsBoundByIndex.contains(where: \.isHittable)
    }
}
