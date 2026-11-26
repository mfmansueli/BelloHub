//
//  InboxAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the inbox screens (2.9 Waitlist, 2.10 BookingRequest, 2.11 RescheduleRequest) and the
/// requests on the Alerts tab, in several localizations, at the default size and at AX5. Slow, so it runs in the Full
/// plan and is skipped by UISmoke. `AUDIT_LOCALES=en,ar` narrows the run while iterating.
@MainActor
final class InboxAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testInboxAtDefaultSize() throws {
        try auditInbox(largestText: false)
    }

    func testInboxAtLargestSize() throws {
        try auditInbox(largestText: true)
    }

    // MARK: - Walk

    private func auditInbox(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.openAlertsTab()
            XCTAssertTrue(app.element("alerts.request.req-ana").waitForExistence(timeout: 10), "\(tag) inbox synced")
            try audit(app, "\(tag) alerts with requests")

            app.scrollToAndTap(prefix: "alerts.request.req-ana.action")
            XCTAssertTrue(app.element("bookingRequest.reason").waitForExistence(timeout: 10), "\(tag) request")
            try auditScrolling(app, "\(tag) booking request")
            app.goBack()

            app.scrollToAndTap(prefix: "alerts.reschedule.rr-camila.action")
            XCTAssertTrue(app.element("rescheduleRequest.requested").waitForExistence(timeout: 10), "\(tag) move")
            try auditScrolling(app, "\(tag) reschedule request")
            app.goBack()

            app.scrollToAndTap(prefix: "alerts.waitlist.action")
            XCTAssertTrue(app.element("waitlist.openTime").waitForExistence(timeout: 10), "\(tag) waitlist")
            try auditScrolling(app, "\(tag) waitlist")
            app.terminate()
        }
    }

    private func auditScrolling(_ app: XCUIApplication, _ screen: String) throws {
        try audit(app, screen)
        app.swipeUp()
        try audit(app, "\(screen), lower half")
        app.swipeDown()
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
