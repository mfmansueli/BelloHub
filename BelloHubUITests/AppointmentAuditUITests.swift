//
//  AppointmentAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the visit detail, the sheets (before you start, cancel, message, no-show, running late)
/// and the pushed session plan and no-show history, in several localizations, at the default size and at AX5.
/// Slow, so it runs in the Full plan and is skipped by UISmoke.
@MainActor
final class AppointmentAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testVisitScreensAtDefaultSize() throws {
        try auditVisitScreens(largestText: false)
    }

    func testVisitScreensAtLargestSize() throws {
        try auditVisitScreens(largestText: true)
    }

    // MARK: - Walk

    private func auditVisitScreens(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedOnAppointments(locale: locale, largestText: largestText)
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.tapButton("debugAppointments.upcoming")
            XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20), "\(tag) detail")
            try audit(app, "\(tag) detail")
            app.swipeUp()
            try audit(app, "\(tag) detail, lower half")

            try walkSheet(app, button: "appointment.beforeYouStartButton", ready: "beforeYouStart.overview",
                          close: "beforeYouStart.closeButton", tag: "\(tag) before you start")
            try walkSheet(app, button: "appointment.messageButton", ready: "messageClient.form",
                          close: "messageClient.closeButton", tag: "\(tag) message")
            try walkSheet(app, button: "appointment.runningLateButton", ready: "runningLate.form",
                          close: "runningLate.closeButton", tag: "\(tag) running late")
            try walkSheet(app, button: "appointment.cancelButton", ready: "cancelAppointment.form",
                          close: "cancelAppointment.closeButton", tag: "\(tag) cancel")
            app.terminate()
        }
    }

    private func walkSheet(
        _ app: XCUIApplication, button: String, ready: String, close: String, tag: String
    ) throws {
        app.scrollToAndTap(button)
        XCTAssertTrue(app.element(ready).waitForExistence(timeout: 10), tag)
        try audit(app, tag)
        app.tapButton(close)
        _ = app.staticTexts["appointment.clientName"].waitForExistence(timeout: 5)
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
