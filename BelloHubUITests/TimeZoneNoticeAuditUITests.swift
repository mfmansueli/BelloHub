//
//  TimeZoneNoticeAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the time-zone notice (tz-mismatch-notice) at AX5, in the audit localizations: the
/// Home card with its three buttons and the Calendar row. Slow, so it runs in the Full plan and is skipped by UISmoke.
@MainActor
final class TimeZoneNoticeAuditUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testNoticeAtLargestSize() throws {
        for locale in AuditRun.locales {
            let tag = "\(locale) AX5"
            let app = XCUIApplication.launchedWithPhoneZone("Europe/Rome", locale: locale, largestText: true)
            XCTAssertTrue(app.element("home.timeZoneNotice.message").waitForExistence(timeout: 10), "\(tag) card")
            try audit(app, "\(tag) home notice")
            app.swipeUp()
            try audit(app, "\(tag) home notice, buttons")
            app.terminate()

            let calendar = XCUIApplication.launchedWithPhoneZone(
                "Europe/Rome", tab: "calendar", locale: locale, largestText: true
            )
            XCTAssertTrue(calendar.element("calendar.timeZoneNotice").waitForExistence(timeout: 10), "\(tag) row")
            try audit(calendar, "\(tag) calendar row")
            calendar.terminate()
        }
    }

    // MARK: - Helpers

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
