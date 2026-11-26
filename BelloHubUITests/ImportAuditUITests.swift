//
//  ImportAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the client import (4.6) and the Ready screen with its shortcut: every audit type but
/// pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`), in the audit localizations, at the default
/// size and at AX5. Slow, so it runs in the Full plan and is skipped by UISmoke. One launch per localization walks
/// the contacts path (with only two free registrations left, so the limit notice, the blocked rows and the plan offer
/// are on screen) and then the spreadsheet path (mapping, the list with skipped rows, the result).
@MainActor
final class ImportAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testImportAtDefaultSize() throws {
        try auditImport(largestText: false)
    }

    func testImportAtLargestSize() throws {
        try auditImport(largestText: true)
    }

    // MARK: - Walk

    private func auditImport(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText,
                arguments: ["-uiContacts", "four", "-uiSpreadsheet", "clients", "-uiRegisteredClients", "8"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.createAccount()
            app.completeSetup()
            let ready = app.staticTexts["onboarding.ready.title"]
            XCTAssertTrue(ready.waitForExistence(timeout: 10), "\(tag) ready")
            try audit(app, "\(tag) ready")

            tapImportOnReady(app)
            XCTAssertTrue(app.staticTexts["importClients.sources.title"].waitForExistence(timeout: 5), "\(tag) sources")
            try audit(app, "\(tag) sources")

            try auditContactsPath(app, tag: tag)
            try auditSpreadsheetPath(app, tag: tag)
            app.terminate()
        }
    }

    private func auditContactsPath(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("importClients.source.contacts")
        XCTAssertTrue(app.staticTexts["importClients.choose.title"].waitForExistence(timeout: 5), "\(tag) choose")
        try audit(app, "\(tag) choose contacts")

        app.tapButton("importClients.importButton")
        XCTAssertTrue(app.staticTexts["importClients.result.title"].waitForExistence(timeout: 5), "\(tag) result")
        try audit(app, "\(tag) result with plan offer")

        app.tapButton("importClients.result.viewClientsButton")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitForExistence(timeout: 5), "\(tag) back to ready")
        tapImportOnReady(app)
        XCTAssertTrue(app.staticTexts["importClients.sources.title"].waitForExistence(timeout: 5))
    }

    private func auditSpreadsheetPath(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("importClients.source.spreadsheet")
        XCTAssertTrue(app.staticTexts["importClients.mapping.title"].waitForExistence(timeout: 5), "\(tag) mapping")
        try audit(app, "\(tag) mapping")

        app.tapButton("importClients.mapping.continueButton")
        XCTAssertTrue(app.staticTexts["importClients.choose.title"].waitForExistence(timeout: 5), "\(tag) choose rows")
        try audit(app, "\(tag) choose rows with skipped entries")

        app.tapButton("importClients.importButton")
        XCTAssertTrue(app.staticTexts["importClients.result.title"].waitForExistence(timeout: 5), "\(tag) result 2")
        try audit(app, "\(tag) result of the spreadsheet")
    }

    /// The Ready screen's import shortcut, scrolled into view first: back from an import the screen can open with the
    /// shortcut below the fold, where tapping it fails ("Activation point invalid", run 4 of AX-A, default size).
    private func tapImportOnReady(_ app: XCUIApplication) {
        let button = app.buttons["onboarding.ready.importButton"]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "no import shortcut on Ready")
        app.bringIntoView(button)
        app.tapButton("onboarding.ready.importButton")
    }

    /// Every audit type but pixel contrast, the label sweep, the reach check and the header check, with the false
    /// positives every suite shares (`XCUIApplication.auditAccessibility`, `AuditIssueFilter`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
