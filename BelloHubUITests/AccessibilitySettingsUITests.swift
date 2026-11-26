//
//  AccessibilitySettingsUITests.swift
//  BelloHubUITests
//

import XCTest

/// The display and motion settings the simulator cannot switch from a test, through their DEBUG launch hooks (CL-02,
/// accessibility-excellence.md section 4 "Settings matrix"): Bold Text really makes the bundled fonts heavier,
/// Differentiate Without Color adds a shape where state rides on color, and every hook launches a usable app. Each
/// launch attaches a screenshot of what it saw, for the design review.
@MainActor
final class AccessibilitySettingsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testBoldTextMakesTheBundledFontsHeavier() {
        let regular = chipWidth("catalog.chip.1", arguments: [])
        let bold = chipWidth("catalog.chip.1", arguments: ["-uiBoldText"])

        // DM Sans semibold is wider than regular: the label of the same chip grows (D34).
        XCTAssertGreaterThan(bold, regular + 1, "Bold Text left the chip label as wide as before")
    }

    func testDifferentiateWithoutColorMarksTheSelectedChip() {
        let selected = chipWidth("catalog.chip.0", arguments: [])
        let marked = chipWidth("catalog.chip.0", arguments: ["-uiDifferentiateWithoutColor"])
        let unselected = chipWidth("catalog.chip.1", arguments: [])
        let unselectedMarked = chipWidth("catalog.chip.1", arguments: ["-uiDifferentiateWithoutColor"])

        XCTAssertGreaterThan(marked, selected + 8, "the selected chip has no check with Differentiate Without Color")
        XCTAssertEqual(unselected, unselectedMarked, accuracy: 0.5, "an unselected chip must not get the check")
    }

    func testEverySettingHookLaunchesAUsableApp() {
        let hooks = ["-uiBoldText", "-uiButtonShapes", "-uiCrossFade", "-uiDimFlashing", "-uiDifferentiateWithoutColor"]
        let catalog = XCUIApplication.launchedForUITests(
            arguments: ["-designCatalog", "-catalogSection", "buttons"] + hooks
        )
        XCTAssertTrue(catalog.buttons["catalog.button.primary"].waitForExistence(timeout: 10))
        XCTAssertTrue(catalog.buttons["catalog.button.plainLink"].exists)
        attachScreenshot(of: catalog, named: "catalog-buttons-all-settings")
        catalog.terminate()

        let home = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome"] + hooks)
        XCTAssertTrue(home.staticTexts["home.greeting"].waitForExistence(timeout: 10), "Home did not open")
        attachScreenshot(of: home, named: "home-all-settings")
        home.openCalendarTab()
        attachScreenshot(of: home, named: "calendar-all-settings")
    }

    /// Bold Text widens every line, so the largest text size is where it would cut words: Home, Calendar and the
    /// catalog's buttons are audited with both on (accessibility-excellence.md section 2.2).
    func testBoldTextAtTheLargestSizeClipsNoText() throws {
        let catalog = XCUIApplication.launchedForUITests(
            arguments: ["-designCatalog", "-catalogSection", "buttons", "-catalogTextSize", "accessibility5",
                        "-uiBoldText"]
        )
        XCTAssertTrue(catalog.buttons["catalog.button.primary"].waitForExistence(timeout: 10))
        try auditClipping(catalog, "catalog buttons")
        catalog.terminate()

        let app = XCUIApplication.launchedForUITests(
            largestText: true, arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiBoldText"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 10), "Home did not open")
        try auditClipping(app, "home")
        app.openCalendarTab()
        try auditClipping(app, "calendar")
    }

    // MARK: - Helpers

    private func chipWidth(_ identifier: String, arguments: [String]) -> CGFloat {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-designCatalog", "-catalogSection", "buttons"] + arguments
        )
        let chip = app.buttons[identifier]
        XCTAssertTrue(chip.waitForExistence(timeout: 10), "\(identifier) is missing")
        let width = chip.frame.width
        attachScreenshot(of: app, named: "chips \(arguments.joined(separator: " "))")
        app.terminate()
        return width
    }

    /// Clipped text only, with the false positives the other audits ignore for the same reasons: text fields, empty
    /// zero-size elements and the navigation bar title.
    private func auditClipping(_ app: XCUIApplication, _ screen: String) throws {
        try app.performAccessibilityAudit(for: [.textClipped]) { issue in
            guard let element = issue.element else { return true }
            if element.elementType == .textView || element.elementType == .textField { return true }
            if element.label.isEmpty, element.frame == .zero { return true }
            let bar = app.navigationBars.firstMatch.frame
            if element.elementType == .staticText, !bar.isEmpty,
               bar.contains(CGPoint(x: element.frame.midX, y: element.frame.midY)) { return true }
            let what = "\(element.identifier) \(element.label)"
            XCTFail("[\(screen), Bold Text, AX5] \(issue.compactDescription): \(what)")
            return true
        }
    }

    private func attachScreenshot(of app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
