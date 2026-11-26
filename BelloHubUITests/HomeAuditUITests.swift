//
//  HomeAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of Home, Follow-ups, the client message sheet, Win back and the Alerts tab, in several
/// localizations, at the default size and at AX5. Slow, so it runs in the Full plan and is skipped by UISmoke.
/// Each screen must render without clipped text and with spoken descriptions in `ar` and at the largest text size.
@MainActor
final class HomeAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testHomeAtDefaultSize() throws {
        try auditHome(largestText: false)
    }

    func testHomeAtLargestSize() throws {
        try auditHome(largestText: true)
    }

    // MARK: - Walk

    private func auditHome(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnHome(locale: locale, largestText: largestText)
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            XCTAssertTrue(app.element("home.next").waitForExistence(timeout: 10), "\(tag) home has visits")
            try audit(app, "\(tag) home")
            app.swipeUp()
            try audit(app, "\(tag) home, lower half")
            app.swipeUp()
            try audit(app, "\(tag) home, bottom")
            try auditFollowUps(app, tag: tag)
            try auditAlerts(app, tag: tag)
            app.terminate()
        }
    }

    /// The follow-up queue (routine-a item 5), opened from Home's "To reach out" card, then a message sheet.
    private func auditFollowUps(_ app: XCUIApplication, tag: String) throws {
        app.scrollToTop()
        app.scrollToAndTap(prefix: "home.reachOut.open")
        XCTAssertTrue(app.element("followUps.subtitle").waitForExistence(timeout: 10), "\(tag) queue")
        XCTAssertTrue(app.elements(prefix: "followUps.row.").firstMatch.waitForExistence(timeout: 10),
                      "\(tag) queue has rows")
        try audit(app, "\(tag) queue")
        app.swipeUp()
        try audit(app, "\(tag) queue, lower half")
        app.swipeDown()
        app.tapButton("followUps.filter.notBack")
        XCTAssertTrue(app.elements(prefix: "followUps.row.").firstMatch.waitForExistence(timeout: 10),
                      "\(tag) not back")
        try audit(app, "\(tag) queue, not back")
        app.scrollToAndTap(prefix: "followUps.action.notBack")
        XCTAssertTrue(app.element("clientMessage.form").waitForExistence(timeout: 10), "\(tag) client message")
        try audit(app, "\(tag) client message")
        app.tapButton("clientMessage.closeButton")
        XCTAssertTrue(app.element("followUps.subtitle").waitForExistence(timeout: 5))
        app.goBack()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
    }

    private func auditAlerts(_ app: XCUIApplication, tag: String) throws {
        app.openAlertsTab()
        try audit(app, "\(tag) alerts")
        app.swipeUp()
        try audit(app, "\(tag) alerts, lower half")
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
