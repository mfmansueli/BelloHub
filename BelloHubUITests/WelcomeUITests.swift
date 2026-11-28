//
//  WelcomeUITests.swift
//  BelloHubUITests
//

import XCTest

/// Welcome (1.1, D114): at the default size the headline, the four rows and both ways in share one plane, in the
/// order VoiceOver reads them, and the sample record is decorative; at AX3 the screen scrolls and keeps every row.
@MainActor
final class WelcomeUITests: XCTestCase {
    private static let features = ["memory", "visits", "day", "link"]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheHeadlineTheFourRowsAndBothWaysInShareOnePlane() {
        let app = XCUIApplication.launchedForUITests(locale: "en")
        let headline = app.staticTexts["welcome.headline"]
        XCTAssertTrue(headline.waitToExist(timeout: 5))
        let apple = app.buttons["signIn.appleButton"].firstMatch
        let phone = app.buttons["welcome.phoneButton"]
        XCTAssertTrue(apple.exists && phone.exists)
        var above = headline.frame
        for feature in Self.features {
            let row = app.element("welcome.feature.\(feature)")
            XCTAssertTrue(row.exists, "no \(feature) row")
            XCTAssertGreaterThanOrEqual(row.frame.minY, above.maxY - 1, "\(feature) is not under the one before it")
            above = row.frame
        }
        XCTAssertLessThanOrEqual(above.maxY, apple.frame.minY, "the last row is not above Sign in with Apple")
        XCTAssertTrue(appleCanBeTapped(app) && phone.isHittable)
        XCTAssertEqual(apple.frame.height, phone.frame.height, accuracy: 1, "the Apple capsule is not button height")
        let sample = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa"))
        XCTAssertEqual(sample.count, 0, "VoiceOver reads the decorative sample record")
        keepScreenshot(app, named: "welcome-en-default")
    }

    /// The text grows past the screen: the content scrolls under the pinned buttons and the last row comes into view
    /// whole above them; nothing is cut or shrunk.
    func testAtAX3TheScreenScrollsAndKeepsEveryRow() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        )
        XCTAssertTrue(app.staticTexts["welcome.headline"].waitToExist(timeout: 5))
        XCTAssertTrue(appleCanBeTapped(app))
        keepScreenshot(app, named: "welcome-en-AX3-top")
        let last = app.element("welcome.feature.link")
        XCTAssertTrue(app.scrollUntilExists(last), "the last row never came into the tree")
        let apple = app.buttons["signIn.appleButton"].firstMatch
        app.bringIntoView(last, clearOf: apple)
        XCTAssertLessThanOrEqual(last.frame.maxY, apple.frame.minY, "the last row stays under the buttons")
        XCTAssertGreaterThanOrEqual(last.frame.minY, 0)
        keepScreenshot(app, named: "welcome-en-AX3-end")
    }

    // MARK: - Helpers

    /// In a UI-test launch a transparent button with the same identifier covers Apple's (`UITestAppleOverlay`), and
    /// only that one answers taps.
    private func appleCanBeTapped(_ app: XCUIApplication) -> Bool {
        app.buttons.matching(identifier: "signIn.appleButton").allElementsBoundByIndex.contains(where: \.isHittable)
    }
}
